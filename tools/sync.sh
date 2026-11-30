#!/bin/sh
# Общий синк всех репозиториев из папки проектов (как Sync в GitHub Desktop, сразу для всех):
# fetch + pull --ff-only по текущей ветке. Грязный working tree, detached HEAD и расходящиеся
# ветки НЕ трогаем — только отчёт. Push — только с явным --push и без --force.
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

usage() {
  echo "Общий синк всех репозиториев из папки проектов"
  echo "  sh tools/sync.sh                  # все репозитории в DRM_ROOT (default: G:\\Mega\\git): fetch + pull --ff-only"
  echo "  sh tools/sync.sh --push           # то же + push веток, ушедших вперёд (обычный push, без force)"
  echo "  DRM_ROOT=/other/folder sh tools/sync.sh   # другая папка"
  echo "  sh tools/sync.sh --root /other/folder     # папка аргументом"
  echo "  sh tools/projects.sh                      # вкладка «Другие проекты»: сводка по всем репо"
}

PUSH=0
ROOT_ARG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT_ARG=$2; shift 2 ;;
    --root=*) ROOT_ARG=${1#--root=}; shift ;;
    --push) PUSH=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "неизвестный аргумент: $1"; usage; exit 2 ;;
  esac
done
ROOT=$(lib_root "$ROOT_ARG")

DIRS=$(lib_repo_dirs "$ROOT" yes)
if [ -z "$DIRS" ]; then
  echo "в папке '$ROOT' git-репозиториев не найдено"
  exit 1
fi

UPDATED=0; FRESH=0; AHEAD=0; PUSHED=0; DIVERGED=0; SKIPPED=0; ERRORS=0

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
    if [ "$PUSH" -eq 1 ]; then
      if git -C "$dir" push -u origin "$branch" >/dev/null 2>&1; then
        echo "PUSH  $label ($branch) — новая ветка запушена"
        PUSHED=$((PUSHED + 1))
      else
        echo "ERROR $label ($branch) — push новой ветки не удался"
        ERRORS=$((ERRORS + 1))
      fi
    else
      echo "AHEAD $label ($branch) — ветки нет на remote (push: sh tools/sync.sh --push)"
      AHEAD=$((AHEAD + 1))
    fi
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
    if [ "$PUSH" -eq 1 ]; then
      if git -C "$dir" push origin "$branch" >/dev/null 2>&1; then
        echo "PUSH  $label ($branch) — запушено $ahead commit(s)"
        PUSHED=$((PUSHED + 1))
      else
        echo "ERROR $label ($branch) — push не удался (ahead=$ahead)"
        ERRORS=$((ERRORS + 1))
      fi
    else
      echo "AHEAD $label ($branch) — впереди на $ahead (push: sh tools/sync.sh --push)"
      AHEAD=$((AHEAD + 1))
    fi
  else
    echo "DIVER $label ($branch) — расходится (ahead=$ahead behind=$behind), ручной разбор"
    DIVERGED=$((DIVERGED + 1))
  fi
done < "$TMP"
rm -f "$TMP"

TOTAL=$((UPDATED + FRESH + AHEAD + PUSHED + DIVERGED + SKIPPED + ERRORS))
echo ""
echo "=== sync: репо $TOTAL, обновлено $UPDATED, свежие $FRESH, впереди $AHEAD, запушено $PUSHED, расходятся $DIVERGED, пропущено $SKIPPED, ошибок $ERRORS ==="
[ "$ERRORS" -eq 0 ]
