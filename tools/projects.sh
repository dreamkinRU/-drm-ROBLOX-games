#!/bin/sh
# Вкладка «Другие проекты»: сводка по всем репозиториям из общей папки (замена GitHub Desktop).
# Строка на проект: имя, ветка, локальный статус (впереди/отстаёт/расходится/грязный), open PR, последний CI.
# По умолчанию — тихий fetch per repo (актуальные ahead/behind); --offline — совсем без сети (read-only).
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

usage() {
  echo "Вкладка «Другие проекты» — сводка по всем репо из папки проектов"
  echo "  sh tools/projects.sh                 # все репозитории в DRM_ROOT (default: G:\\Mega\\git)"
  echo "  sh tools/projects.sh --no-remote     # без gh-колонок (PR/CI = '-')"
  echo "  sh tools/projects.sh --offline       # совсем без сети: без fetch и без gh (read-only)"
  echo "  DRM_ROOT=/other/folder sh tools/projects.sh   # другая папка"
  echo "  sh tools/projects.sh --root /other/folder     # папка аргументом"
}

REMOTE=1
OFFLINE=0
ROOT_ARG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT_ARG=$2; shift 2 ;;
    --root=*) ROOT_ARG=${1#--root=}; shift ;;
    --no-remote) REMOTE=0; shift ;;
    --offline) OFFLINE=1; REMOTE=0; shift ;;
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

echo "=== Другие проекты ($ROOT) ==="
printf '%-30s %-14s %-24s %-4s %s\n' "проект" "ветка" "локальный статус" "PR" "последний CI"
TMP=$(mktemp)
printf '%s\n' "$DIRS" > "$TMP"
TOTAL=0
while IFS= read -r dir; do
  TOTAL=$((TOTAL + 1))
  name=$(lib_repo_name "$dir")
  [ -n "$name" ] || name=$(basename "$dir")
  if [ "$OFFLINE" -eq 0 ] && git -C "$dir" remote get-url origin >/dev/null 2>&1; then
    git -C "$dir" fetch origin --quiet 2>/dev/null
  fi
  branch=$(git -C "$dir" branch --show-current 2>/dev/null)
  if [ -z "$branch" ]; then
    branch="-"
    st="detached HEAD"
  else
    dirty=$(git -C "$dir" status --porcelain 2>/dev/null)
    if git -C "$dir" show-ref --verify --quiet "refs/remotes/origin/$branch" 2>/dev/null; then
      counts=$(git -C "$dir" rev-list --left-right --count "HEAD...origin/$branch" 2>/dev/null | tr '\t' ' ')
      case "$counts" in ''|*[!0-9\ ]*) counts="0 0" ;; esac
      a=${counts%% *}; b=${counts#* }
      if [ -n "$dirty" ]; then st="грязный (a=$a b=$b)"
      elif [ "$a" -gt 0 ] && [ "$b" -gt 0 ]; then st="расходится a=$a b=$b"
      elif [ "$a" -gt 0 ]; then st="впереди на $a"
      elif [ "$b" -gt 0 ]; then st="отстаёт на $b"
      else st="ок"
      fi
    else
      if [ -n "$dirty" ]; then st="грязный, ветки нет на remote"; else st="ветки нет на remote"; fi
    fi
  fi
  pr="-"; ci="-"
  if [ "$REMOTE" -eq 1 ] && [ -n "$(lib_repo_name "$dir")" ]; then
    r=$(lib_repo_name "$dir")
    if pr=$(gh pr list --repo "$r" --state open --json number --jq 'length' 2>/dev/null); then :; else pr=""; fi
    case "$pr" in ''|*[!0-9]*) pr="-" ;; esac
    if ci=$(gh api "repos/$r/actions/runs?per_page=1" --jq '.workflow_runs[0].conclusion // empty' 2>/dev/null); then :; else ci=""; fi
    case "$ci" in
      success|failure|cancelled|skipped|timed_out|in_progress|queued|pending|requested|action_required) ;;
      *) ci="-" ;;
    esac
  fi
  printf '%-30s %-14s %-24s %-4s %s\n' "$name" "$branch" "$st" "$pr" "$ci"
done < "$TMP"
rm -f "$TMP"
echo "--- всего проектов: $TOTAL | deep-мониторинг: sh tools/check.sh | синк: sh tools/sync.sh ---"
