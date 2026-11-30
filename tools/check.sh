#!/bin/sh
# PM dashboard: мониторинг всех проектов из общей папки (ветки, PR, CI, локальный QA по каждому)
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

usage() {
  echo "PM dashboard: все проекты из общей папки"
  echo "  sh tools/check.sh                              # все git-репозитории в DRM_ROOT (default: G:\\Mega\\git)"
  echo "  DRM_ROOT=/other/folder sh tools/check.sh       # другая общая папка проектов"
  echo "  sh tools/check.sh --root /other/folder         # папка аргументом"
  echo "  sh tools/check.sh owner/repo [owner/repo2 ...] # только перечисленные репозитории"
  echo "  sh tools/projects.sh                           # вкладка «Другие проекты»: сводка по всем репо"
  echo "  sh tools/sync.sh                               # общий синк всех репозиториев папки (fetch + pull)"
}

ROOT_ARG=""
ARGS=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT_ARG=$2; shift 2 ;;
    --root=*) ROOT_ARG=${1#--root=}; shift ;;
    -h|--help) usage; exit 0 ;;
    *) ARGS="$ARGS $1"; shift ;;
  esac
done
ROOT=$(lib_root "$ROOT_ARG")

ALL=""
TMP=$(mktemp)
lib_repo_dirs "$ROOT" yes > "$TMP"
while IFS= read -r d; do
  r=$(lib_repo_name "$d")
  [ -n "$r" ] || continue
  ALL="$ALL$r|$d
"
done < "$TMP"
rm -f "$TMP"
ALL=$(printf '%s' "$ALL" | sort -u)

if [ -z "$ARGS" ]; then
  LIST=$ALL
else
  LIST=""
  for a in $ARGS; do
    case "$a" in
      */*) ;;
      *) echo "пропуск: '$a' не owner/repo"; continue ;;
    esac
    line=$(printf '%s\n' "$ALL" | grep -F "$a|" | head -n 1)
    LIST="$LIST${line:-$a|}
"
  done
fi
if [ -z "$LIST" ]; then
  echo "папка '$ROOT' недоступна или пуста — fallback на текущий репозиторий"
  r=$(lib_repo_name .)
  [ -n "$r" ] || r="dreamkinRU/-drm-ROBLOX-games"
  LIST="$r|.
"
fi

command -v gh >/dev/null 2>&1 || echo "warn: 'gh' не найден — remote-части (PR/CI) будут с ошибками"

TOTAL=0
FAILED_REPOS=0
FAILED_RUNS=0

monitor() {
  repo=$1; dir=$2
  TOTAL=$((TOTAL + 1))
  echo ""
  echo "=== $repo${dir:+  [$dir]} ==="
  echo "--- branches on remote ---"
  if [ -n "$dir" ]; then
    git -C "$dir" ls-remote --heads origin | sed 's|refs/heads/||' | awk '{print $2}' | sort
  else
    git ls-remote --heads "https://github.com/$repo.git" | sed 's|refs/heads/||' | awk '{print $2}' | sort
  fi
  echo "--- open PRs ---"
  gh pr list --repo "$repo" --state open --json number,headRefName,title --jq '.[] | [.number, .headRefName, .title] | @tsv'
  echo "--- last 8 CI runs ---"
  gh api "repos/$repo/actions/runs?per_page=8" --jq '.workflow_runs[] | [.head_branch, .conclusion] | @tsv'
  echo "--- failed runs (last 50) ---"
  f=$(gh api "repos/$repo/actions/runs?per_page=50" --jq '[.workflow_runs[] | select(.conclusion=="failure")] | length' 2>/dev/null)
  case "$f" in ''|*[!0-9]*) f=0 ;; esac
  echo "$f"
  FAILED_RUNS=$((FAILED_RUNS + f))
  if [ "$f" -gt 0 ]; then FAILED_REPOS=$((FAILED_REPOS + 1)); fi
  echo "--- local lua QA ---"
  qa=$dir
  if [ -z "$qa" ] && [ "$(lib_repo_name .)" = "$repo" ]; then qa=.; fi
  if [ -n "$qa" ] && ls "$qa"/src/*.lua >/dev/null 2>&1; then
    python3 "$SCRIPT_DIR/lua_check.py" "$qa"/src/*.lua
  else
    echo "$repo: локального src нет — QA на игровых ветках в CI"
  fi
}

TMP=$(mktemp)
printf '%s\n' "$LIST" > "$TMP"
while IFS='|' read -r repo dir; do
  [ -n "$repo" ] && monitor "$repo" "$dir"
done < "$TMP"
rm -f "$TMP"

echo ""
echo "=== summary: проектов $TOTAL, с failed CI: $FAILED_REPOS, всего failed runs: $FAILED_RUNS ==="
