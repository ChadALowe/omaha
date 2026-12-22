"""Build a standalone Omaha.html and Omaha.zip using Python 3.9+."""

import base64
import json
import re
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "dist"
THREE = "vendor/three.module.min.js"


def data_url(data, mime):
    return "data:" + mime + ";base64," + base64.b64encode(data).decode("ascii")


def module(source):
    # Relative imports cannot be resolved against a data URL. Convert them to
    # bare names so the shared import map can serve them even on file://.
    source = source.replace("from './" + THREE + "'", "from 'three'")
    source = source.replace("from './", "from '")
    return data_url(source.encode(), "text/javascript")


def build():
    imports = {"three": data_url((ROOT / THREE).read_bytes(), "text/javascript")}
    for name in ["vendor/BufferGeometryUtils.js", "weapons.js", "soldiers.js",
                 "environment.js", "assets.js"]:
        imports[name] = module((ROOT / name).read_text(encoding="utf-8"))

    images = {}
    for folder in ["art", "sprites", "previews"]:
        for path in sorted((ROOT / folder).iterdir()):
            if path.suffix in (".png", ".jpg", ".webp"):
                mime = "image/" + path.suffix[1:].replace("jpg", "jpeg")
                images[path.relative_to(ROOT).as_posix()] = data_url(path.read_bytes(), mime)

    home = (ROOT / "index.html").read_text(encoding="utf-8")
    bonus = (ROOT / "belfry.html").read_text(encoding="utf-8")
    title_css = (ROOT / "title.css").read_text(encoding="utf-8")
    head, home = home.split('<link rel="stylesheet" href="title.css">')
    menu_css, home = home.split("<body>")
    menu_css = re.sub(r'<script type="importmap">.*?</script>', '', menu_css)
    menu_css = menu_css.replace("</head>", "") + "<style>" + title_css + "</style>"
    bonus = bonus[bonus.index("<style>"):]
    templates = []
    for name, page in [("campaign", menu_css + home), ("belfry", bonus)]:
        markup, code = page.split('<script type="module">')
        imports[name] = module(code.split("</script>")[0])
        markup = markup.replace('href="belfry.html"', 'href="#belfry"')
        markup = markup.replace('href="./index.html"', 'href="#campaign"')
        templates.append(f'<template id="page-{name}">{markup}</template>')

    # Activate only one renderer, input handler set and sound system. Reload
    # when switching games, including when using the browser's Back button.
    result = head + '<script type="importmap">' + json.dumps({"imports": imports}) + '</script>'
    result += '</head><body>' + "".join(templates)
    result += '<script>window.omahaImages=' + json.dumps(images) + ';</script>'
    result += """
<script type="module">
const game=location.hash==='#belfry'?'belfry':'campaign';
document.body.append(document.getElementById('page-'+game).content);
if(game==='belfry')document.title='OMAHA • The Belfry';
else {
  document.querySelector('#title-screen img').src=omahaImages['previews/omaha.png'];
  document.getElementById('title-screen').style.setProperty('--skyline',
    'url("'+omahaImages['previews/belfry.jpg']+'")');
}
addEventListener('hashchange',()=>location.reload());
await import(game);
</script>
</body></html>
"""
    result = result.replace('url("previews/belfry.jpg")', 'var(--skyline)')
    result = result.replace('src="previews/omaha.png"', '')
    license_text = (ROOT / "vendor/THREE-LICENSE.txt").read_text(encoding="utf-8")
    return (result + "<!-- Three.js and BufferGeometryUtils\n" + license_text + "-->").encode()


if __name__ == "__main__":
    OUTPUT.mkdir(exist_ok=True)
    data = build()
    (OUTPUT / "Omaha.html").write_bytes(data)
    with zipfile.ZipFile(OUTPUT / "Omaha.zip", "w", zipfile.ZIP_DEFLATED) as package:
        package.writestr("Omaha.html", data)
    print("Built", OUTPUT / "Omaha.zip")
