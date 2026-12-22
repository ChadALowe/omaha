"""Campaign smoke test. Run with Python, Playwright and Chromium installed.

    python tests/campaign.py

Serves this checkout on a temporary loopback port. No unlocks or saves needed.
"""

from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from shutil import which
from threading import Thread

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]


class GameFiles(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass  # Most optional sprite overrides intentionally return 404.


# Drive the normal game update and input handlers, independent of GPU frame rate.
# Keep Playwright's own animation frames working.
INIT = """
const raf = window.requestAnimationFrame;
window.requestAnimationFrame = callback => callback.name === 'frame' ? 0 : raf(callback);
HTMLElement.prototype.requestPointerLock = () => Promise.resolve();
"""

DEPLOY = """
({index, scoped, kit}) => {
  const g = window.__game, p = g.P;
  const id = g.MISSIONS[index].id;
  function check(condition, message) {
    if (!condition) throw Error(id + ': ' + message);
  }
  function tick(count) {
    for (let n = 0; n < count; n++) {
      g.update(1 / 30);
      if (g.CIN.on) g.onKey('Space');
      g.poseGun(1 / 30);
    }
  }
  const wrap = document.getElementById('wrap');
  function mouse(type, button) {
    wrap.dispatchEvent(new MouseEvent(type, {button, bubbles: true}));
  }
  function fire() {
    const shots = g.stats().shots;
    mouse('mousedown', 0);
    tick(1);
    mouse('mouseup', 0);
    check(g.stats().shots === shots + 1, 'fire did not register');
  }

  g.selectMission(index);
  check(g.state === 'brief' && g.MS.id === id, 'mission selection');
  if (scoped) g.setSel(5);
  if (kit) {
    g.onKey('Enter');
    g.setSel(kit.slot);
    for(let i=0;i<(kit.optic||0);i++)g.onKey('KeyO');
    g.drawUI();
  }
  g.deploy();
  p.invul = true;
  tick(24);
  check(g.state === 'play' && !g.CIN.on, 'intro did not exit to play');
  check([p.x,p.y,p.z,...g.cam.position.toArray()].every(Number.isFinite), 'camera');
  const mounted = id === 'water' || id === 'flak';
  const modern = ['dead-channel','glass-quarter','last-light'].includes(id);
  const primary = kit ? kit.id : scoped ? 'springfield' : mounted ? 'bar' : modern ? 'l119' : 'garand';
  const secondary = modern ? 'p226' : g.MS.silPistol ? 'coltsd' : 'colt';
  const [rifle, pistol] = p.slots;
  check(rifle.id === primary && p.wi === 0 && pistol.id === secondary, 'loadout');
  check(!!p.heli?.mount === mounted, 'mounted gun state');
  check(g.views[primary].g.visible === (!mounted && !kit && !modern && primary !== 'garand'), '3D weapon visibility');
  for (const u of g.units) {
    const map = u.spr.material.map;
    check(map.image.width > 0 && map.image.height > 0, 'missing sprite for ' + u.art);
    check([...u.spr.position.toArray(),...map.offset.toArray(),u.spr.material.rotation]
      .every(Number.isFinite), 'invalid sprite pose for ' + u.art);
    if (['ally','german','ally_sas','contractor'].includes(u.art)) {
      check(map.image.width > 512 && map.image.height > 64, 'missing animation atlas for ' + u.art);
    }
  }
  g.render();
  g.drawUI();
  check(g.renderer.info.render.calls > 0 && !g.renderer.getContext().isContextLost(), 'WebGL');

  if (mounted) {
    const mag = rifle.mag;
    g.onKey('KeyQ');
    g.onKey('KeyR');
    fire();
    check(!p.reloadT && !p.nextSlot && rifle.mag === mag && !p.wi, 'mounted gun changed infantry kit');
  } else if (scoped) {
    mouse('mousedown', 2);
    tick(9);
    g.drawUI();
    check(p.ads === 1 && !g.views.springfield.g.visible && g.cam.fov < 20, 'scope');
    mouse('mouseup', 2);
  } else if (['drop', 'bocage', 'dead-channel'].includes(id)) {
    mouse('mousedown', 2);
    tick(9);
    for (const item of [rifle, pistol]) {
      if (item === pistol) {
        g.onKey('KeyQ');
        tick(2);
        check(!p.wi && p.swapT > 0, 'new gun appeared before the old one lowered');
        tick(24);
        check(p.wi === 1 && !p.swapT, 'sidearm draw');
      }
      check(p.ads === 1, 'sights did not settle for ' + item.id);
      g.drawUI();
      const {mag, res} = item;
      fire();
      check(item.mag === mag - 1, 'round count for ' + item.id);
      g.onKey('KeyR');
      tick(Math.floor(15 * p.reloadTot));
      g.drawUI();
      check(p.reloadT > 0 && !p.ads && item.res === res, 'reload timing for ' + item.id);
      tick(Math.ceil(15 * p.reloadTot) + 12);
      check(!p.reloadT && item.mag === mag && item.res === res - 1 && p.ads === 1,
            'reload completion for ' + item.id);
    }
    mouse('mouseup', 2);
    g.onKey('KeyF');
    tick(6);
    g.drawUI();
    check(p.slash > 0 && !p.ads, 'knife');
    tick(12);
    pistol.mag = 1;
    fire();
    g.onKey('KeyQ');
    tick(20);
    check(!p.autoLoad && !p.reloadT && !p.wi && !pistol.mag, 'stale automatic reload after swap');
    fire();
    g.onKey('KeyR');
    tick(7);
    const ammo = rifle.mag + rifle.res;
    g.onKey('KeyQ');
    tick(20);
    check(!p.reloadT && p.wi === 1 && rifle.mag + rifle.res === ammo, 'cancelled reload');
  }
  if (id==='dead-channel' && (!kit || kit.slot===1)) {
    const bypass=!!kit;
    if(bypass){
      Object.assign(p,{x:-14,z:93.5});tick(54);
      check(g.MS.f.alarm.on,'alarm bypass');
    }
    Object.assign(p,{x:-20,z:57});tick(4);
    Object.assign(p,{x:-18,z:50.4});tick(100);
    const expected=bypass?8:11;
    check(g.SG.i===3 && g.MS.f.yard.length===expected,'gate response');
    g.CK.use=true;g.deploy();
    check(g.MS.f.alarm.on===bypass && g.MS.f.yard.length===expected,'alarm checkpoint');
    check(p.slots[0].id===primary,'checkpoint weapon');
  }
  return [id, primary, secondary, g.units.length];
}
"""


def exercise(browser, url):
    page = browser.new_page(viewport={"width": 800, "height": 450})
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.add_init_script(INIT)
    page.goto(url)
    page.wait_for_function("!!window.__game", timeout=90000)
    ids = page.evaluate("__game.MISSIONS.map(m => m.id)")
    assert len(set(ids)) == len(ids) == 18, ids
    for i in range(len(ids)):
        result = page.evaluate(DEPLOY, {"index": i, "scoped": False})
        print("Pass", *result, flush=True)
    print("Scope", *page.evaluate(DEPLOY, {"index": ids.index("bocage"), "scoped": True}))
    for slot, weapon in [(2, "thompson"), (6, "trench"), (4, "bar")]:
        print("Kit", *page.evaluate(DEPLOY, {
            "index": ids.index("bocage"), "kit": {"slot": slot, "id": weapon},
        }), flush=True)
    for slot, weapon in enumerate(['l119','mp5sd','l129','bullpup','shotgun','lmg']):
        print('Modern', *page.evaluate(DEPLOY, {
            'index': ids.index('dead-channel'),
            'kit': {'slot': slot, 'id': weapon, 'optic': 1 + slot % 2},
        }), flush=True)
    assert not errors, errors


if __name__ == "__main__":
    files = partial(GameFiles, directory=str(ROOT))
    with ThreadingHTTPServer(("127.0.0.1", 0), files) as server, sync_playwright() as pw:
        Thread(target=server.serve_forever, daemon=True).start()
        browser = pw.chromium.launch(
            executable_path=which("chromium"),
            args=["--enable-unsafe-swiftshader", "--disable-dev-shm-usage"],
        )
        try:
            exercise(browser, f"http://127.0.0.1:{server.server_port}/")
        finally:
            browser.close()
            server.shutdown()
