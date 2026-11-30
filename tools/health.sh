#!/bin/sh
# health.sh — здоровье каждой игры одной таблицей: CI, PR, lua QA, secret-scan, PUBLISH.md. Только отчёт.
REPO="dreamkinRU/-drm-ROBLOX-games"
cd "$(dirname "$0")/.." || exit 1
printf "%-30s %-10s %-6s %-5s %-8s %s\n" ИГРА CI PR LUA SECRETS PUBLISH
git ls-remote --heads "https://github.com/$REPO.git" 'vibe/g*' 2>/dev/null | awk '{print $2}' | sed 's|refs/heads/||' | sort | while read -r b; do
  slug=${b#vibe/}; slug=${slug%-adb8c0}
  sha=$(gh api "repos/$REPO/branches/$b" --jq '.commit.sha' 2>/dev/null)
  ci=$(gh api "repos/$REPO/commits/$sha/check-runs?per_page=3" --jq '.check_runs[0].conclusion' 2>/dev/null); ci=${ci:-—}
  pr=$(gh api "repos/$REPO/pulls?head=dreamkinRU:$b&state=open" --jq '.[0].number // "—"' 2>/dev/null)
  git fetch -q origin "$b:refs/remotes/origin/$b" 2>/dev/null
  wt="/tmp/health-$slug"
  git worktree remove --force "$wt" 2>/dev/null
  git worktree add -q --detach "$wt" "refs/remotes/origin/$b" 2>/dev/null || { printf "%-30s worktree FAIL\n" "$slug"; continue; }
  cd "$wt" || continue
  if python3 tools/lua_check.py src/*.lua >/dev/null 2>&1; then lua=OK; else lua=FAIL; fi
  if grep -rqiE 'ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|BEGIN [A-Z ]*PRIVATE KEY|ROBLOSECURITY' --include='*.lua' --include='*.py' . --exclude-dir=.git >/dev/null 2>&1; then sec=FAIL; else sec=OK; fi
  if [ -f docs/PUBLISH.md ]; then pub=OK; else pub=НЕТ; fi
  printf "%-30s %-10s %-6s %-5s %-8s %s\n" "$slug" "$ci" "$pr" "$lua" "$sec" "$pub"
  cd - >/dev/null 2>&1
  git worktree remove --force "$wt" 2>/dev/null
done
