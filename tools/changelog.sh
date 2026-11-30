#!/bin/sh
# changelog.sh <slug> [from-tag] — release notes ветки игры: коммиты между тегами slug-vN (или от from-tag).
# Использование: sh tools/changelog.sh g01-star-forge [g01-star-forge-v2]
REPO="dreamkinRU/-drm-ROBLOX-games"
slug=$1
[ -n "$slug" ] || { echo "использование: changelog.sh <slug> [from-tag]" >&2; exit 2; }
cd "$(dirname "$0")/.." || exit 1
br="vibe/$slug-adb8c0"
git fetch -q origin "$br:refs/remotes/origin/$br" "refs/tags/$slug-v*:refs/tags/$slug-v*" 2>/dev/null
from=${2:-$(git tag -l "$slug-v*" | sort -V | tail -1)}
if [ -n "$from" ]; then
  echo "## $slug — изменения с $from"
  git log --oneline "$from..refs/remotes/origin/$br" | sed 's/^/ - /'
else
  echo "## $slug — все коммиты (тегов $slug-v* пока нет)"
  git log --oneline "refs/remotes/origin/$br" | sed 's/^/ - /'
fi
