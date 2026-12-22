# Omaha ’44

Play the 18 missions of **The Long Road** and **Shadow Tide** from Campaign.
**The Belfry** is a separate operation on the title screen. You can play it
immediately, and return via Main Menu when paused or at the end. It has its
own checkpoint and leaves campaign stars and unlocks alone.

In The Belfry, choose the M1 Garand, Thompson, M97 or BAR before deploying.
All four come with a suppressed M1911. Hold Fire for automatic bursts with
the Thompson or BAR. The M97 reloads one shell at a time. Fire to interrupt
once a shell is loaded. A checkpoint retry keeps your primary selection.

## Shadow Tide

Choose **Shadow Tide** on the title screen, open **Dead Channel** and choose
a weapon. The raid at Keld Port leads into **Glass Quarter** and **Last Light**.
You can start this act without completing the WWII missions.

Pick the L119 Carbine, MP5-SD, L129 Marksman, Kite Bullpup, M12 Pump or Atlas LMG.
Press **O** or tap **Sight** to cycle three compatible sights for your primary.
Use **Q** or the sidearm card to change pistols before deploying.

At Keld Port, stand by the panel beside the red container on the left until
the bypass bar fills. Do this before reaching Port Control to keep three
reinforcements away from Gate 03.

## Play

Open the extracted `Omaha.html` from a packaged build in a current browser
with WebGL 2. For a source checkout, run `play.bat` on Windows or start a
local server from the repository root with Python 3.

```sh
python -m http.server 8044 --bind 127.0.0.1
```

Open [Omaha on localhost](http://127.0.0.1:8044/). Three.js r170 and the art
are included. Keep using the same browser and address to see your existing
campaign progress.

Use **Controls** on the title screen for the full bindings. The first
campaign mission, **Night Drop**, offers the M1 Garand and a suppressed
M1911. Press **Q** in the loadout to cycle sidearms. During play, hold
the right mouse button to aim, use **R** to reload, **Q** to swap and **F**
for the knife. **V** toggles the classic campaign palette and HUD. On a
phone, play in landscape and use the onscreen controls.

## Artwork

- `weapons.js` shares the layered first-person Garand, Thompson, M97, BAR, M1911, M1911 SD and
  knife artwork with The Belfry. The other guns keep their individual models.
- `soldiers.js` animates standard US and German troops from the generated
  sheets. The specialist, winter and modern uniforms keep their own strips.
- `environment.js` supplies generated building, street and vehicle textures.
- [Custom sprite guide](sprites/README.md) covers PNG overrides and Aseprite
  templates. Run the packager again after changing artwork.

## Build and test

`python tools/package.py` uses the Python 3.9+ standard library to create
`dist/Omaha.html` and `dist/Omaha.zip`. The archive contains a single HTML
file. Both game modes share the same embedded assets.

The smoke tests need Python Playwright and Chromium. After installing
Playwright, run `python -m playwright install chromium` if Chromium is
unavailable on your path.

```sh
python tests/campaign.py
python tests/package.py
```

The campaign test starts all 18 missions, skips their opening cinematics,
and exercises combat and weapon handling. The package test loads the HTML
from the ZIP with external resources blocked and navigates between modes
using touch emulation.

Three.js and BufferGeometryUtils are distributed under the
[MIT license](vendor/THREE-LICENSE.txt).

## Reserve artwork

See the [source art catalog and implementation guide](reserve/README.md) for
full-resolution ImageGen PNGs, the searchable local viewer, named sprite
rectangles and extraction commands. This library stays out of the game ZIP.
