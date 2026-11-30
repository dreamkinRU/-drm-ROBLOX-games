#!/bin/sh
# Обзор «Другие проекты»: ВСЕ папки исходной папки (DRM_ROOT / --root / default G:\Mega\git) —
# и git-репозитории (имя, ветка, статус, PR, CI), и просто папки с файлами. В конце — сколько
# репо на GitHub ещё не склонировано (клонировать: sh tools/sync.sh --clone-missing).
# --offline — совсем без сети, --no-remote — без gh (PR/CI и список GitHub = '-').
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

usage() {
  echo "Обзор «Другие проекты» — все папки исходной папки проектов"
  echo "  sh tools/projects.sh                 # папка DRM_ROOT (default: G:\\Mega\\git)"
  echo "  sh tools/projects.sh --offline       # без сети: без fetch и gh"
  echo "  sh tools/projects.sh --no-remote     # без gh (PR/CI = '-')"
  echo "  DRM_ROOT=/other/folder sh tools/projects.sh   # другая исходная папка"
  echo "  sh tools/projects.sh --root /other/folder     # папка аргументом"
}

REMOTE=1
OFFLINE=0
ROOT_ARG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT_ARG=$2; shift 2 ;;
    --root=*) ROOT_ARG=${1#--root=}; shift ;;
    --offline) OFFLINE=1; REMOTE=0; shift ;;
    --no-remote) REMOTE=0; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "неизвестный аргумент: $1"; usage; exit 2 ;;
  esac
done
ROOT=$(lib_root "$ROOT_ARG")

DIRS=$(lib_all_dirs "$ROOT")
if [ -z "$DIRS" ]; then
  echo "в папке '$ROOT' ничего нет"
  exit 1
fi

echo "=== Обзор: Другие проекты ($ROOT) ==="
printf '%-30s %-14s %-24s %-4s %s\n' "проект" "ветка" "локальный статус" "PR" "последний CI"
TMP=$(mktemp)
printf '%s\n' "$DIRS" > "$TMP"
TOTAL=0; REPOS=0; NONGIT=0
while IFS= read -r dir; do
  TOTAL=$((TOTAL + 1))
  base=${dir##*/}
  if [ ! -d "$dir/.git" ]; then
    NONGIT=$((NONGIT + 1))
    printf '%-30s %-14s %-24s %-4s %s\n' "$base" "-" "папка без git" "-" "-"
    continue
  fi
  REPOS=$((REPOS + 1))
  name=$(lib_repo_name "$dir")
  [ -n "$name" ] || name=$base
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

missing=""
if [ "$REMOTE" -eq 1 ]; then
  for r in $(gh repo list --limit 300 --json nameWithOwner --jq '.[].nameWithOwner' 2>/dev/null); do
    n=${r##*/}
    [ -e "$ROOT/$n" ] || missing="$missing $n"
  done
fi
if [ "$REMOTE" -eq 0 ]; then
  echo "--- всего папок: $TOTAL (git-репо $REPOS, папок без git $NONGIT) | офлайн: список GitHub не запрашивался ---"
elif [ -n "$missing" ]; then
  k=$(printf '%s\n' $missing | wc -w)
  echo "--- всего папок: $TOTAL (git-репо $REPOS, папок без git $NONGIT) | на GitHub не склонировано: $k ---"
  echo "не склонированы: $(printf '%s\n' $missing | head -n 10 | tr '\n' ' ')"
  echo "клонировать все недостающие: sh tools/sync.sh --clone-missing"
else
  echo "--- всего папок: $TOTAL (git-репо $REPOS, папок без git $NONGIT) | все репо GitHub склонированы ---"
fi
echo "deep-мониторинг: sh tools/check.sh | синк (только получение): sh tools/sync.sh"
