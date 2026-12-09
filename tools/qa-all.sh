#!/bin/sh
# QA всех игровых веток. Ненулевой код при любой ошибке.
set -u
cd "$(dirname "$0")/.." || exit 1
tmp=$(mktemp -d) || exit 1
wt="$tmp/worktree"
cleanup() {
  git worktree remove --force "$wt" >/dev/null 2>&1 || :
  rm -rf "$tmp"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
if ! git ls-remote --heads origin 'vibe/g*' > "$tmp/refs"; then
  echo "ERROR: cannot enumerate game branches" >&2
  exit 1
fi
awk '{print $2}' "$tmp/refs" | sed 's|refs/heads/||' | sort > "$tmp/branches"
if [ ! -s "$tmp/branches" ]; then
  echo "ERROR: no game branches found" >&2
  exit 1
fi
failed=0
count=0
printf '%-32s %-6s %-8s %s\n' BRANCH LUA SECRETS STATUS
while IFS= read -r b; do
  count=$((count+1))
  if ! git fetch -q origin "$b" || ! git worktree add -q --detach "$wt" FETCH_HEAD; then
    printf '%-32s %s\n' "$b" "FETCH/WORKTREE FAIL"
    failed=1
    continue
  fi
  if (cd "$wt" && python3 tools/lua_check.py src/*.lua); then lua=OK; else lua=FAIL; fi
  pat1='ghp_[A-Za-z0-9]'; pat1="${pat1}{20,}"
  pat2='github_pat_'; pat2="${pat2}[A-Za-z0-9_]{20,}"
  pat3='BEGIN [A-Z ]*PRIVATE KEY'
  pat4='ROBLO'"SECURITY"
  grep -rqiE "$pat1|$pat2|$pat3|$pat4" --include='*.lua' --include='*.py' --exclude-dir=.git "$wt"
  rc=$?
  case "$rc" in 1) sec=OK;; *) sec=FAIL;; esac
  st=OK
  if [ "$lua" != OK ] || [ "$sec" != OK ]; then st=FAIL; failed=1; fi
  printf '%-32s %-6s %-8s %s\n' "$b" "$lua" "$sec" "$st"
  if ! git worktree remove --force "$wt"; then
    echo "ERROR: cannot remove temporary worktree" >&2
    exit 1
  fi
done < "$tmp/branches"
printf 'Checked %s branches; exit=%s\n' "$count" "$failed"
exit "$failed"
