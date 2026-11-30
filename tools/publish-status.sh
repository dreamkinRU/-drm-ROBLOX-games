#!/bin/sh
# publish-status.sh [--fast] — сводка GO/NO-GO по всем игровым веткам vibe/g*.
#   default : полный tools/publish-check.sh на каждую ветку (секреты, lua QA, CI, PUBLISH.md) — медленнее, точнее
#   --fast  : только GitHub API (CI head + наличие docs/PUBLISH.md + открытый PR) — быстро
REPO="dreamkinRU/-drm-ROBLOX-games"
SELF=$(cd "$(dirname "$0")/.." && pwd)
. "$SELF/tools/ghapi.sh"
FAST=0
[ "${1:-}" = "--fast" ] && FAST=1
lsremote=$(git -C "$SELF" -c http.lowSpeedLimit=1 -c http.lowSpeedTime=8 ls-remote --heads origin 'vibe/g*' 2>/dev/null)
[ -n "$lsremote" ] || lsremote=$(git -C "$SELF" for-each-ref --format='%(objectname) %(refname)' 'refs/remotes/origin/vibe/g*' 2>/dev/null | awk '{gsub("refs/remotes/origin/","refs/heads/",$2); print}')
branches=$(printf '%s\n' "$lsremote" | awk '{print $2}' | sed 's|refs/heads/||' | sort)
[ -n "$branches" ] || branches=$(apic 'branches?per_page=100' | py 'import sys,json
for b in json.load(sys.stdin): print(b["name"])' | grep '^vibe/g' | sort)
[ -n "$branches" ] || { echo "нет веток vibe/g* — проверь gh auth login" >&2; exit 2; }
prs=$(apic 'pulls?state=open&per_page=100' | py 'import sys,json
for p in json.load(sys.stdin): print(p["head"]["ref"] + "\t" + str(p["number"]))')
if [ "$FAST" = "1" ]; then
  printf '%-8s %-34s %-7s %-10s %-10s %s\n' GAME BRANCH PUB CI COMMIT PR
  runs1=$(apic 'actions/runs?per_page=100' | py 'import sys,json
for w in json.load(sys.stdin).get("workflow_runs", []): print(w["head_branch"] + "\t" + str(w["conclusion"]))')
  for b in $branches; do
    slug=${b#vibe/}; slug=${slug%-adb8c0}
    ci=$(printf '%s\n' "$runs1" | awk -F'\t' -v x="$b" '$1==x{print $2; exit}')
    [ -n "$ci" ] || ci="—"
    pr=$(printf '%s\n' "$prs" | awk -F'\t' -v b="$b" '$1==b{print $2; exit}')
    [ -n "$pr" ] || pr="—"
    sha=$(printf '%s\n' "$lsremote" | awk -v x="refs/heads/$b" '$2==x{print $1; exit}')
    [ -n "$sha" ] || sha=$(git -C "$SELF" rev-parse --verify "refs/remotes/origin/$b" 2>/dev/null)
    ld="—"
    if [ -n "$sha" ]; then ld=$(git -C "$SELF" log -1 --format=%ci "$sha" 2>/dev/null | cut -c1-10); fi
    [ -n "$ld" ] || ld="—"
    if git -C "$SELF" cat-file -e "refs/remotes/origin/$b:docs/PUBLISH.md" 2>/dev/null || { [ -n "$sha" ] && git -C "$SELF" cat-file -e "$sha:docs/PUBLISH.md" 2>/dev/null; }; then pubmd=1; else
      pubmd=$(apic "contents/docs/PUBLISH.md?ref=$b" | py 'import sys,json
try: print("1" if json.load(sys.stdin).get("sha") else "")
except Exception: print("")')
    fi
    if [ "$ci" = "—" ]; then
      if [ -n "$pubmd" ]; then pub="GO?"; else pub="—"; fi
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
