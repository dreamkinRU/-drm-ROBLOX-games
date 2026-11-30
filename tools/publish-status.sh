#!/bin/sh
# publish-status.sh [--fast] — сводка GO/NO-GO по всем игровым веткам vibe/g*.
#   default : полный tools/publish-check.sh на каждую ветку (секреты, lua QA, CI, PUBLISH.md) — медленнее, точнее
#   --fast  : только GitHub API (CI head + наличие docs/PUBLISH.md + открытый PR) — быстро
REPO="dreamkinRU/-drm-ROBLOX-games"
SELF=$(cd "$(dirname "$0")/.." && pwd)
. "$SELF/tools/ghapi.sh"
FAST=0
[ "${1:-}" = "--fast" ] && FAST=1
branches=$(git ls-remote --heads origin 'vibe/g*' 2>/dev/null | awk '{print $2}' | sed 's|refs/heads/||' | sort)
[ -n "$branches" ] || branches=$(apic 'branches?per_page=100' | py 'import sys,json
for b in json.load(sys.stdin): print(b["name"])' | grep '^vibe/g' | sort)
[ -n "$branches" ] || { echo "нет веток vibe/g* — проверь gh auth login" >&2; exit 2; }
prs=$(apic 'pulls?state=open&per_page=100' | py 'import sys,json
for p in json.load(sys.stdin): print(p["head"]["ref"] + "\t" + str(p["number"]))')
if [ "$FAST" = "1" ]; then
  printf '%-8s %-34s %-7s %-10s %-10s %s\n' GAME BRANCH PUB CI COMMIT PR
  for b in $branches; do
    slug=${b#vibe/}; slug=${slug%-adb8c0}
    sha=$(apic "branches/$b" | py 'import sys,json
try: print(json.load(sys.stdin)["commit"]["sha"])
except Exception: print("")')
    ci=$(apic "commits/$sha/check-runs?per_page=5" | py 'import sys,json
try: print(json.load(sys.stdin)["check_runs"][0]["conclusion"])
except Exception: print("")')
    [ -n "$ci" ] || ci=$(apic "actions/runs?per_page=20&branch=$b" | py 'import sys,json
try: print(json.load(sys.stdin)["workflow_runs"][0]["conclusion"])
except Exception: print("")')
    pubmd=$(apic "contents/docs/PUBLISH.md?ref=$b" | py 'import sys,json
try: print(json.load(sys.stdin).get("sha") or "")
except Exception: print("")')
    pr=$(printf '%s\n' "$prs" | awk -F'\t' -v b="$b" '$1==b{print $2; exit}')
    [ -n "$ci" ] || ci="—"
    [ -n "$pr" ] || pr="—"
    ld=$(apic "branches/$b" | py 'import sys,json
try: print(json.load(sys.stdin)["commit"]["commit"]["committer"]["date"][:10])
except Exception: print("")')
    [ -n "$ld" ] || ld="—"
    if [ "$ci" = "—" ]; then pub="—"
    elif [ "$ci" = "failure" ] || [ -z "$pubmd" ]; then pub="NO-GO"
    else pub="GO"; fi
    printf '%-8s %-34s %-7s %-10s %-10s %s\n' "$slug" "$b" "$pub" "$ci" "$ld" "$pr"
  done
else
  printf '%-8s %-34s %s\n' GAME BRANCH PUBLISH-CHECK
  for b in $branches; do
    slug=${b#vibe/}; slug=${slug%-adb8c0}
    out=$(sh "$SELF/tools/publish-check.sh" "$b" 2>/dev/null)
    res=$(printf '%s\n' "$out" | grep '^ИТОГ:' | head -1 | sed 's/^ИТОГ: //')
    printf '%-8s %-34s %s\n' "$slug" "$b" "${res:-нет данных}"
  done
fi
