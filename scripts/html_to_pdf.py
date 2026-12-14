#!/usr/bin/env python3
"""Render the Pandoc-generated thesis HTML to PDF with Chromium."""
from pathlib import Path
import sys
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parent.parent
html = Path(sys.argv[1]) if len(sys.argv) > 1 else root / "docs" / "thesis.html"
out = Path(sys.argv[2]) if len(sys.argv) > 2 else root / "docs" / "thesis.pdf"

with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page(viewport={"width": 1200, "height": 1600})
    page.goto(html.resolve().as_uri(), wait_until="networkidle")
    # Give MathJax time to finish, then force a typeset if it is present.
    page.wait_for_timeout(1500)
    page.evaluate("() => window.MathJax && window.MathJax.typesetPromise ? window.MathJax.typesetPromise() : null")
    page.wait_for_timeout(1500)
    page.pdf(
        path=str(out),
        format="A4",
        print_background=True,
        margin={"top": "20mm", "bottom": "20mm", "left": "18mm", "right": "18mm"},
        display_header_footer=True,
        header_template="<div></div>",
        footer_template=(
            "<div style='font-family: Inter, sans-serif; font-size: 8px; color: #6b7280;"
            " width: 100%; padding: 0 18mm; display: flex; justify-content: space-between;'>"
            "<span>Two Plus Two Is Four — A Mechanized Thesis</span>"
            "<span><span class='pageNumber'></span> / <span class='totalPages'></span></span>"
            "</div>"
        ),
    )
    browser.close()

print(f"wrote {out}")
