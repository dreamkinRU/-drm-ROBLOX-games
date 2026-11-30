#!/bin/sh
# publish-status.sh [--fast] — сводка GO/NO-GO по всем игровым веткам vibe/g*.
#   default : полный tools/publish-check.sh на каждую ветку (секреты, lua QA, CI, PUBLISH.md) — медленнее, точнее
#   --fast  : только GitHub API (CI head + наличие docs/PUBLISH.md + открытый PR) — быстро
REPO="dreamkinRU/-drm-ROBLOX-games"
SELF=$(cd "$(dirname "$0")/.." && pwd)
FAST=0
[ "${1:-}" = "--fast" ] && FAST=1
branches=$(gh api "repos/$REPO/branches?per_page=100" --jq '.[].name' 2>/dev/null | grep '^vibe/g' | sort)
[ -n "$branches" ] || { echo "нет веток vibe/g* — проверь gh auth login" >&2; exit 2; }
prs=$(gh pr list --repo "$REPO" --state open --json number,headRefName --jq '.[] | [.headRefName, .number] | @tsv' 2>/dev/null)
if [ "$FAST" = "1" ]; then
  printf '%-8s %-34s %-7s %-10s %-10s %s\n' GAME BRANCH PUB CI COMMIT PR
  for b in $branches; do
    slug=${b#vibe/}; slug=${slug%-adb8c0}
    sha=$(gh api "repos/$REPO/branches/$b" --jq '.commit.sha' 2>/dev/null)
    ci=$(gh api "repos/$REPO/commits/$sha/check-runs?per_page=5" --jq '.check_runs[0].conclusion' 2>/dev/null)
    [ -n "$ci" ] || ci=$(gh api "repos/$REPO/actions/runs?per_page=20&branch=$b" --jq '.workflow_runs[0].conclusion' 2>/dev/null)
    pubmd=$(gh api "repos/$REPO/contents/docs/PUBLISH.md?ref=$b" -q '.sha' 2>/dev/null)
    pr=$(printf '%s\n' "$prs" | awk -F'\t' -v b="$b" '$1==b{print $2; exit}')
    [ -n "$ci" ] || ci="—"
    [ -n "$pr" ] || pr="—"
    ld=$(gh api "repos/$REPO/branches/$b" --jq '.commit.commit.committer.date // ""' 2>/dev/null | cut -c1-10)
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
