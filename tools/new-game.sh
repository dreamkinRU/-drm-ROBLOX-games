#!/bin/sh
# new-game.sh g11 "Название игры" "жанр" [--dry] — новая игра из шаблона g01:
# ветка vibe/g11-<slug>-adb8c0 + draft PR в main. Панель подхватит ветку сама (она читает список vibe/g*).
# --dry — только локально, без push/PR.
REPO="dreamkinRU/-drm-ROBLOX-games"
ID=$1; NAME=$2; GENRE=$3; DRY=0
[ "${4:-}" = "--dry" ] && DRY=1
if [ -z "$ID" ] || [ -z "$NAME" ]; then echo "использование: new-game.sh g11 \"Название\" \"жанр\" [--dry]" >&2; exit 2; fi
slug=$(printf '%s' "$NAME" | sed -e 's/Ё/yo/g; s/А/a/g; s/Б/b/g; s/В/v/g; s/Г/g/g; s/Д/d/g; s/Е/e/g; s/Ж/zh/g; s/З/z/g; s/И/i/g; s/Й/y/g; s/К/k/g; s/Л/l/g; s/М/m/g; s/Н/n/g; s/О/o/g; s/П/p/g; s/Р/r/g; s/С/s/g; s/Т/t/g; s/У/u/g; s/Ф/f/g; s/Х/h/g; s/Ц/ts/g; s/Ч/ch/g; s/Ш/sh/g; s/Щ/sch/g; s/Ы/y/g; s/Э/e/g; s/Ю/yu/g; s/Я/ya/g; s/ё/yo/g; s/ж/zh/g; s/х/h/g; s/ц/ts/g; s/ч/ch/g; s/ш/sh/g; s/щ/sch/g; s/ю/yu/g; s/я/ya/g; s/а/a/g; s/б/b/g; s/в/v/g; s/г/g/g; s/д/d/g; s/е/e/g; s/з/z/g; s/и/i/g; s/й/y/g; s/к/k/g; s/л/l/g; s/м/m/g; s/н/n/g; s/о/o/g; s/п/p/g; s/р/r/g; s/с/s/g; s/т/t/g; s/у/u/g; s/ф/f/g; s/ы/y/g; s/э/e/g; s/ъ//g; s/ь//g' -e 's/[^a-z0-9]\+/-/g' -e 's/--*/-/g' -e 's/^-//' -e 's/-$//')
[ -n "$slug" ] || slug="game"
br="vibe/$ID-$slug-adb8c0"
SELF=$(cd "$(dirname "$0")/.." && pwd)
cd "$SELF" || exit 1
git fetch -q origin "vibe/g01-star-forge-adb8c0:refs/remotes/origin/vibe/g01-star-forge-adb8c0" || exit 2
wt="/tmp/newgame-$ID"
git worktree remove --force "$wt" 2>/dev/null
git worktree add -q --detach "$wt" refs/remotes/origin/vibe/g01-star-forge-adb8c0 || exit 2
cd "$wt" || exit 2
sed -i "s/g01-star-forge/$ID-$slug/g" src/Game.lua
sed -i "1s|.*|# $ID — $NAME ($GENRE)|" README.md
python3 tools/lua_check.py src/*.lua || { echo "lua QA FAIL — шаблон сломан?" >&2; exit 1; }
git add -A
git -c commit.gpgsign=false -c user.email=dev@drm.local -c user.name=drmRobloxStudio commit -q -m "feat($ID-$slug): $NAME — шаблон от g01 (StoreName=$ID-$slug)"
if [ "$DRY" = 1 ]; then echo "DRY: ветка $br создана локально в $wt, без push/PR"; exit 0; fi
sha=$(git rev-parse HEAD)
git push -q origin "$sha:$br" || { echo "push FAIL" >&2; exit 1; }
gh pr create --repo "$REPO" --draft --head "$br" --base main \
  --title "feat($ID-$slug): $NAME — Roblox MVP + premium layer" \
  --body "Автосоздано tools/new-game.sh из шаблона g01. Чек-лист публикации: docs/PUBLISH.md на ветке." \
  && echo "ветка $br запушена, draft PR создан"
cd "$SELF" && git worktree remove --force "$wt" 2>/dev/null
