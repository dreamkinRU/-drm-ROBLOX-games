#!/bin/sh
# Общий синк всех репозиториев из папки проектов (каждая папка — свой GitHub-проект):
# fetch + pull --ff-only по текущей ветке, ТОЛЬКО НА ПОЛУЧЕНИЕ (push не делаем никогда).
# Грязный working tree, detached HEAD и расходящиеся ветки НЕ трогаем — только отчёт.
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

usage() {
  echo "Общий синк всех репозиториев из папки проектов"
  echo "  sh tools/sync.sh                  # все репозитории в DRM_ROOT (default: G:\\Mega\\git): fetch + pull --ff-only, только получение"
  echo "  DRM_ROOT=/other/folder sh tools/sync.sh   # другая папка"
  echo "  sh tools/sync.sh --root /other/folder     # папка аргументом"
  echo "  sh tools/sync.sh --clone-missing [owner/repo ...]   # доклонировать недостающие репо GitHub в папку (папки не затираем), затем обычный синк"
  echo "  sh tools/sync.sh --clone-missing --owner ORG        # ...репо организации ORG (без аргументов — все репо текущего gh-юзера)"
  echo "  sh tools/projects.sh                      # Обзор «Другие проекты»: все папки + что не склонировано"
}

CLONE=0
OWNER=""
CLONE_ARGS=""
ROOT_ARG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT_ARG=$2; shift 2 ;;
    --root=*) ROOT_ARG=${1#--root=}; shift ;;
    --clone-missing) CLONE=1; shift ;;
    --owner) OWNER=$2; shift 2 ;;
    --owner=*) OWNER=${1#--owner=}; shift ;;
    -h|--help) usage; exit 0 ;;
    *) if [ "$CLONE" -eq 1 ]; then CLONE_ARGS="$CLONE_ARGS $1"; else echo "неизвестный аргумент: $1"; usage; exit 2; fi; shift ;;
  esac
done
ROOT=$(lib_root "$ROOT_ARG")

clone_missing() {
  base=${DRM_CLONE_URL_BASE:-https://github.com}
  if [ -n "$CLONE_ARGS" ]; then
    list=$CLONE_ARGS
  elif [ -n "$OWNER" ]; then
    list=$(gh repo list "$OWNER" --limit 300 --json nameWithOwner --jq '.[].nameWithOwner' 2>/dev/null)
  else
    list=$(gh repo list --limit 300 --json nameWithOwner --jq '.[].nameWithOwner' 2>/dev/null)
  fi
  if [ -z "$list" ]; then echo "нет списка репо для клонирования (gh repo list пуст или ошибка)"; return; fi
  for r in $list; do
    name=${r##*/}
    name=${name%.git}
    if [ -e "$ROOT/$name" ]; then
      echo "SKIP  $r — папка $ROOT/$name уже есть (не затираем)"
      continue
    fi
    case "$r" in *://*|/*) url=$r ;; *) url="$base/$r.git" ;; esac
    if git clone --quiet "$url" "$ROOT/$name" 2>/dev/null; then
      echo "CLONE $r -> $ROOT/$name"
    else
      echo "ERROR $r — clone не удался"
    fi
  done
}

if [ "$CLONE" -eq 1 ]; then
  echo "=== clone-missing в $ROOT ==="
  clone_missing
  echo ""
fi

DIRS=$(lib_repo_dirs "$ROOT" yes)
if [ -z "$DIRS" ]; then
  echo "в папке '$ROOT' git-репозиториев не найдено"
  exit 1
fi

UPDATED=0; FRESH=0; AHEAD=0; DIVERGED=0; SKIPPED=0; ERRORS=0

TMP=$(mktemp)
printf '%s\n' "$DIRS" > "$TMP"
while IFS= read -r dir; do
  name=$(lib_repo_name "$dir")
  label=${name:-$dir}
  if ! git -C "$dir" remote get-url origin >/dev/null 2>&1; then
    echo "SKIP  $label — нет remote origin"
    SKIPPED=$((SKIPPED + 1)); continue
  fi
  branch=$(git -C "$dir" branch --show-current 2>/dev/null)
  if [ -z "$branch" ]; then
    echo "SKIP  $label — detached HEAD"
    SKIPPED=$((SKIPPED + 1)); continue
  fi
  if ! git -C "$dir" fetch origin --quiet 2>/dev/null; then
    echo "ERROR $label — fetch не удался"
    ERRORS=$((ERRORS + 1)); continue
  fi
  newbranch=0
  if git -C "$dir" show-ref --verify --quiet "refs/remotes/origin/$branch"; then
    counts=$(git -C "$dir" rev-list --left-right --count "HEAD...origin/$branch" 2>/dev/null | tr '\t' ' ')
    case "$counts" in ''|*[!0-9\ ]*) counts="0 0" ;; esac
    ahead=${counts%% *}; behind=${counts#* }
  else
    ahead=0; behind=0; newbranch=1
  fi
  if [ -n "$(git -C "$dir" status --porcelain 2>/dev/null)" ]; then
    echo "SKIP  $label ($branch) — незакоммиченные изменения (ahead=$ahead behind=$behind)"
    SKIPPED=$((SKIPPED + 1)); continue
  fi
  if [ "${newbranch:-0}" = "1" ]; then
    echo "AHEAD $label ($branch) — ветки нет на remote (синк только на получение; push вручную)"
    AHEAD=$((AHEAD + 1))
  elif [ "$behind" -gt 0 ] && [ "$ahead" -eq 0 ]; then
    if git -C "$dir" merge --ff-only "origin/$branch" >/dev/null 2>&1; then
      echo "UPD   $label ($branch) — pulled $behind commit(s)"
      UPDATED=$((UPDATED + 1))
    else
      echo "ERROR $label ($branch) — ff-only merge не удался"
      ERRORS=$((ERRORS + 1))
    fi
  elif [ "$ahead" -eq 0 ] && [ "$behind" -eq 0 ]; then
    echo "OK    $label ($branch) — уже свежий"
    FRESH=$((FRESH + 1))
  elif [ "$ahead" -gt 0 ] && [ "$behind" -eq 0 ]; then
    echo "AHEAD $label ($branch) — впереди на $ahead (синк только на получение; push вручную)"
    AHEAD=$((AHEAD + 1))
  else
    echo "DIVER $label ($branch) — расходится (ahead=$ahead behind=$behind), ручной разбор"
    DIVERGED=$((DIVERGED + 1))
  fi
done < "$TMP"
rm -f "$TMP"

TOTAL=$((UPDATED + FRESH + AHEAD + DIVERGED + SKIPPED + ERRORS))
echo ""
echo "=== sync (только получение): репо $TOTAL, обновлено $UPDATED, свежие $FRESH, впереди $AHEAD, расходятся $DIVERGED, пропущено $SKIPPED, ошибок $ERRORS ==="
[ "$ERRORS" -eq 0 ]
