#!/bin/sh
# check-panel.sh [html] — валидация панели: HTML-парсер + node --check всех <script> (тема, ROI и т.д.)
# Использование: sh tools/studio.sh studio.html && sh tools/check-panel.sh studio.html
f=${1:-studio.html}
[ -f "$f" ] || { echo "нет $f — сначала: sh tools/studio.sh"; exit 2; }
python3 -c "import sys; from html.parser import HTMLParser; HTMLParser().feed(open(sys.argv[1], encoding='utf-8').read()); print('html ok')" "$f"
python3 -c "
import re, sys
s = open(sys.argv[1], encoding='utf-8').read()
for i, sc in enumerate(re.findall(r'<script>(.*?)</script>', s, re.S)):
    open('/tmp/panel-s%d.js' % i, 'w').write(sc)
" "$f"
if command -v node >/dev/null 2>&1; then
  for j in /tmp/panel-s*.js; do node --check "$j" || { echo "JS FAIL: $j"; exit 1; }; done
  echo "js ok"
else
  echo "node не найден — JS-проверка пропущена"
fi
