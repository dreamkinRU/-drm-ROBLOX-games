#!/bin/sh
# publish-check.sh [ветка] — pre-publish gate (GO/NO-GO). Без аргумента — текущая ветка (если в ней есть src/),
# с аргументом (напр. vibe/g01-star-forge-adb8c0) — временный worktree этой ветки.
# Проверяет: secret-scan, lua QA, CI ветки, ID монетизации (warning), docs/PUBLISH.md.
REPO="dreamkinRU/-drm-ROBLOX-games"
SELF=$(cd "$(dirname "$0")/.." && pwd)
. "$SELF/tools/ghapi.sh"
BR=${1:-$(git -C "$SELF" branch --show-current 2>/dev/null)}
[ -n "$BR" ] || { echo "не удалось определить ветку — передай аргументом: sh tools/publish-check.sh vibe/gXX-..." >&2; exit 2; }
CLEANUP=""
if [ -z "$1" ] && [ -d "$SELF/src" ]; then
  WORK="$SELF"
else
  git -C "$SELF" fetch -q origin "$BR:refs/remotes/origin/$BR" || { echo "fetch $BR FAIL" >&2; exit 2; }
  WORK="/tmp/publish-check-$BR"
  git -C "$SELF" worktree remove --force "$WORK" 2>/dev/null
  git -C "$SELF" worktree add -q --detach "$WORK" "refs/remotes/origin/$BR" || { echo "worktree FAIL" >&2; exit 2; }
  CLEANUP="$WORK"
fi
cd "$WORK" || exit 2
echo "== publish-check: ветка $BR =="
fail=0
if grep -rniE 'ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|BEGIN [A-Z ]*PRIVATE KEY|ROBLOSECURITY' --include='*.lua' --include='*.py' . --exclude-dir=.git >/dev/null 2>&1; then echo "SECRETS: FAIL (credential-like паттерн)"; fail=1; else echo "SECRETS: ok"; fi
if [ -d src ]; then
  if python3 tools/lua_check.py src/*.lua >/dev/null 2>&1; then echo "LUA QA: ok"; else echo "LUA QA: FAIL"; fail=1; fi
fi
sha=$(apic "branches/$BR" | py 'import sys,json
try: print(json.load(sys.stdin)["commit"]["sha"])
except Exception: print("")')
ci=$(apic "commits/$sha/check-runs?per_page=5" | py 'import sys,json
try: print(json.load(sys.stdin)["check_runs"][0]["conclusion"])
except Exception: print("")')
[ -n "$ci" ] || ci=$(apic "actions/runs?per_page=100&branch=$BR" | py 'import sys,json
try: print(json.load(sys.stdin)["workflow_runs"][0]["conclusion"])
except Exception: print("")')
echo "CI (head ветки): ${ci:-нет данных}"
[ "$ci" = "failure" ] && { echo "CI: FAIL — чини перед публикацией"; fail=1; }
if [ -f src/Game.lua ]; then
  ids0=$(grep -cE 'PassId = 0|PROD_[A-Z]+ = 0' src/Game.lua 2>/dev/null); ids0=${ids0:-0}
  echo "ID монетизации: нулей в Game.lua = $ids0 (0 = заглушка, ок до создания в Creator Dashboard)"
  [ "$ids0" -gt 0 ] && echo "  -> после создания Game Pass/Dev Products подставь ID: Core.PassId, PROD_* (Game.lua), BADGES (Pro.lua)"
fi
if [ -f docs/PUBLISH.md ]; then echo "docs/PUBLISH.md: есть"; else echo "docs/PUBLISH.md: НЕТ"; fail=1; fi
if [ -f icon.png ]; then echo "icon.png: есть"; else echo "icon.png: НЕТ — добавь иконку (в Studio: Configure → Icon)"; fi
[ -n "$CLEANUP" ] && git -C "$SELF" worktree remove --force "$CLEANUP" 2>/dev/null
if [ $fail -eq 0 ]; then echo "ИТОГ: GO — ручной Publish в Studio по docs/PUBLISH.md"; else echo "ИТОГ: NO-GO — почини FAIL-пункты выше"; exit 1; fi
