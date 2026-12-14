#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

pandoc docs/thesis.md \
  --standalone \
  --toc \
  --toc-depth=2 \
  --mathml \
  --css docs/style.css \
  --metadata title="Two Plus Two Is Four" \
  --metadata subtitle="A Mechanized Thesis in Six Foundations" \
  --metadata author="The 2+2=4 Formalization Project" \
  --metadata lang=en \
  -o docs/thesis.html

python3 scripts/html_to_pdf.py docs/thesis.html docs/thesis.pdf
