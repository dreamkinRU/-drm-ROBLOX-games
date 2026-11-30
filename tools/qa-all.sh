#!/bin/sh
# qa-all.sh — локальный QA всех игровых веток vibe/g*: lua block-balance + secret-scan. Только отчёт, без пуша.
# Использование: sh tools/qa-all.sh
REPO="dreamkinRU/-drm-ROBLOX-games"
cd "$(dirname "$0")/.." || exit 1
printf "%-24s %-6s %-8s %s\n" ВЕТКА LUA SECRETS СТАТУС
git ls-remote --heads "https://github.com/$REPO.git" 'vibe/g*' 2>/dev/null | awk '{print $2}' | sed 's|refs/heads/||' | sort | while read -r b; do
  slug=$(printf '%s' "$b" | sed 's/^vibe\///; s/-adb8c0$//')
  git fetch -q origin "$b:refs/remotes/origin/$b" || { printf "%-24s %s\n" "$slug" "FETCH FAIL"; continue; }
  wt="/tmp/qa-$slug"
  git worktree remove --force "$wt" 2>/dev/null
  if ! git worktree add -q --detach "$wt" "refs/remotes/origin/$b" 2>/dev/null; then printf "%-24s %s\n" "$slug" "WORKTREE FAIL"; continue; fi
  cd "$wt" || continue
  if python3 tools/lua_check.py src/*.lua >/dev/null 2>&1; then lua=OK; else lua=FAIL; fi
  if grep -rniE 'ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|BEGIN [A-Z ]*PRIVATE KEY|ROBLOSECURITY' --include='*.lua' --include='*.py' . --exclude-dir=.git >/dev/null 2>&1; then sec=FAIL; else sec=OK; fi
  st=OK; [ "$lua" = FAIL ] && st=FAIL; [ "$sec" = FAIL ] && st=FAIL
  printf "%-24s %-6s %-8s %s\n" "$slug" "$lua" "$sec" "$st"
  cd - >/dev/null 2>&1 || cd "$(dirname "$0")/.."
  git worktree remove --force "$wt" 2>/dev/null
done
