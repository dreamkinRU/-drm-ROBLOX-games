#!/bin/sh
# PM dashboard: одна команда = полный статус проекта (ветки, PR, CI, локальный QA)
REPO="dreamkinRU/-drm-ROBLOX-games"
echo "=== branches on remote ==="
git ls-remote --heads "https://github.com/$REPO.git" | sed 's|refs/heads/||' | awk '{print $2}' | sort
echo "=== open PRs ==="
gh pr list --repo "$REPO" --state open --json number,headRefName,title --jq '.[] | [.number, .headRefName, .title] | @tsv'
echo "=== last 8 CI runs ==="
gh api "repos/$REPO/actions/runs?per_page=8" --jq '.workflow_runs[] | [.head_branch, .conclusion] | @tsv'
echo "=== failed runs (if any) ==="
gh api "repos/$REPO/actions/runs?per_page=50" --jq '[.workflow_runs[] | select(.conclusion=="failure") | .head_branch] | length'
echo "=== local lua QA (текущая ветка) ==="
if ls src/*.lua >/dev/null 2>&1; then python3 tools/lua_check.py src/*.lua; else echo "main: нет src (ожидаемо), QA на игровых ветках в CI"; fi
