"""Exercise the single-file release offline after running tools/package.py."""

from pathlib import Path
from shutil import which
from zipfile import ZipFile

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
URL = "http://127.0.0.1/Omaha.html"


def exercise(page, data):
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)[:180]))

    def offline(route):
        if route.request.is_navigation_request() and route.request.url.split("#")[0] == URL:
            route.fulfill(body=data, content_type="text/html")
        else:
            errors.append("Unexpected request " + route.request.url[:160])
            route.abort()

    page.route("**/*", offline)
    page.set_default_timeout(90000)
    page.goto(URL)
    page.wait_for_function("!!window.__game")
    assert page.locator("#title-screen img").evaluate("img => img.naturalWidth > 0")
    print("Campaign ready", flush=True)
    page.locator("#campaign").tap()
    page.wait_for_function("__game.state==='missions'")
    page.get_by_text("Main menu", exact=True).first.tap()
    page.wait_for_function("__game.state==='title'")
    page.locator('a[href="#belfry"]').tap()
    page.wait_for_function("!!document.querySelector('[data-key=aim]')")
    print("Belfry ready", flush=True)
    page.locator("#start").tap()
    page.wait_for_function("document.getElementById('mobileCount').textContent==='8'")
    page.locator('[data-key="KeyP"]').tap()
    page.locator('a[href="#campaign"]').tap()
    page.wait_for_function("!!window.__game && !document.getElementById('title-screen').hidden")
    assert not errors, errors
    print("Returned to campaign without external requests", flush=True)


if __name__ == "__main__":
    with ZipFile(ROOT / "dist/Omaha.zip") as archive:
        assert archive.namelist() == ["Omaha.html"]
        data = archive.read("Omaha.html")
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(
            executable_path=which("chromium"),
            args=["--enable-unsafe-swiftshader", "--disable-dev-shm-usage"],
        )
        page = browser.new_page(viewport={"width":844,"height":390},is_mobile=True,has_touch=True)
        page.on("pageerror", lambda exc: print("Page error", str(exc)[:180], flush=True))
        try:
            exercise(page, data)
        finally:
            browser.close()
