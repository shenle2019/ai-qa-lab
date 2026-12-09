"""Verify the local always-on instance renders the console pages."""

import json
from pathlib import Path

from playwright.sync_api import sync_playwright

BASE = "http://127.0.0.1:8000/ui/"
OUT = Path(__file__).resolve().parents[2] / "docs" / "shots"
ROUTES = [
    ("portfolio", "/#/portfolio"),
    ("projects", "/#/projects"),
    ("skilldocs", "/#/skill-docs"),
    ("overview", "/#/overview"),
]


def main() -> None:
    report = {}
    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page(viewport={"width": 1440, "height": 1000})
        errors = []
        page.on("pageerror", lambda e: errors.append(str(e)))

        for name, route in ROUTES:
            page.goto(BASE + route.lstrip("/"), wait_until="networkidle")
            page.wait_for_timeout(900)
            h1 = page.locator("h1").first.inner_text().strip() if page.locator("h1").count() else ""
            report[name] = {
                "url": page.url,
                "h1": h1,
                "cards": page.locator(".pf-card").count(),
                "rows": page.locator("table tbody tr").count(),
                "console_errors": len(errors),
            }
            page.screenshot(path=str(OUT / f"local-ui-{name}.png"))

        report["errors"] = errors[:5]
        browser.close()

    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
