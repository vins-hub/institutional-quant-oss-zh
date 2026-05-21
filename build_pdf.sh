#!/usr/bin/env bash
# Build PDF from README + all content/*.md
# Uses Chrome headless (NEVER weasyprint - CJK 亂碼)

set -euo pipefail
cd "$(dirname "$0")"

OUTPUT="三大投行開源量化工具精解-繁中-合輯.pdf"
COMBINED="/tmp/iquant_combined.md"
HTML="/tmp/iquant_combined.html"

# 1) Concatenate README + all content/*.md with page breaks
{
  cat README.md
  echo
  echo
  echo '\pagebreak'
  echo
  echo
  for f in content/00-original-tweet.md \
           content/01-why-institutions-open-source.md \
           content/02-magic-trace-deep.md \
           content/03-gs-quant-deep.md \
           content/04-perspective-deep.md \
           content/05-three-tools-stack.md \
           content/06-comparison-with-jasonzhu-stack.md \
           content/07-learning-path.md \
           content/08-relation-to-vinshub-methodology.md; do
    cat "$f"
    echo
    echo
    echo '\pagebreak'
    echo
    echo
  done
} > "$COMBINED"

# 2) Markdown → HTML via pandoc (with CJK-aware CSS)
pandoc "$COMBINED" -o "$HTML" \
  --standalone \
  --metadata title="三大投行開源量化工具精解（繁中）" \
  --metadata author="vinshub" \
  --metadata date="2026-05-21" \
  --toc \
  --toc-depth=2 \
  --css=<(cat <<'CSS'
@page { size: A4; margin: 2cm; }
body {
  font-family: -apple-system, BlinkMacSystemFont, "PingFang TC", "PingFang SC", "Microsoft YaHei", sans-serif;
  font-size: 11pt;
  line-height: 1.6;
  max-width: 820px;
  margin: 0 auto;
  color: #1a1a1a;
}
h1, h2, h3, h4 { font-weight: 700; line-height: 1.3; }
h1 { font-size: 22pt; border-bottom: 2px solid #1a1a1a; padding-bottom: 6px; margin-top: 24px; }
h2 { font-size: 16pt; border-bottom: 1px solid #888; padding-bottom: 4px; margin-top: 20px; }
h3 { font-size: 13pt; margin-top: 16px; }
h4 { font-size: 11.5pt; margin-top: 12px; }
code {
  font-family: "Menlo", "SF Mono", "Cascadia Mono", monospace;
  font-size: 9.5pt;
  background: #f3f4f6;
  padding: 1px 4px;
  border-radius: 3px;
}
pre {
  background: #f9fafb;
  border: 1px solid #e5e7eb;
  border-radius: 6px;
  padding: 10px 14px;
  font-size: 9pt;
  line-height: 1.45;
  overflow-x: auto;
}
pre code { background: transparent; padding: 0; font-size: inherit; }
blockquote {
  border-left: 4px solid #6b7280;
  padding: 4px 14px;
  margin-left: 0;
  color: #374151;
  background: #f9fafb;
}
table {
  border-collapse: collapse;
  width: 100%;
  margin: 10px 0;
  font-size: 9.5pt;
}
th, td {
  border: 1px solid #d1d5db;
  padding: 6px 10px;
  text-align: left;
  vertical-align: top;
}
th { background: #f3f4f6; font-weight: 600; }
a { color: #2563eb; text-decoration: none; }
a:hover { text-decoration: underline; }
hr { border: none; border-top: 1px solid #e5e7eb; margin: 20px 0; }
ul, ol { padding-left: 26px; }
li { margin: 3px 0; }
strong { font-weight: 700; }
em { font-style: italic; }
CSS
)

# 3) Chrome headless → PDF (NEVER weasyprint)
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
if [[ ! -x "$CHROME" ]]; then
  CHROME="$(which google-chrome || which chromium || true)"
fi
if [[ -z "${CHROME}" ]]; then
  echo "Error: Chrome not found" >&2
  exit 1
fi

"$CHROME" \
  --headless \
  --disable-gpu \
  --no-pdf-header-footer \
  --virtual-time-budget=10000 \
  --print-to-pdf="$OUTPUT" \
  "file://$HTML"

echo "OK -> $OUTPUT ($(du -h "$OUTPUT" | cut -f1))"
