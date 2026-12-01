#!/bin/sh
# merge-ready.sh [--do] — PR, готовые к merge: open + последний CI run ветки = success + mergeable=true.
#   без аргументов — только список;   --do — merge --squash каждого (нужен gh auth или PAT: DRM_GH_TOKEN / ~/.ghrules.txt).
REPO="dreamkinRU/-drm-ROBLOX-games"
. "$(dirname "$0")/ghapi.sh"
DO=${1:-}
runs1=$(apic 'actions/runs?per_page=100' | py 'import sys,json
for w in json.load(sys.stdin).get("workflow_runs", []): print(w["head_branch"] + "\t" + str(w.get("conclusion")))')
for b in $(apic 'branches?per_page=100' | py 'import sys,json
try:
    for b in json.load(sys.stdin):
        if b["name"].startswith("vibe/g"): print(b["name"])
except Exception: pass'); do
  r=$(apic "actions/runs?branch=$b&per_page=3" | py 'import sys,json
try:
    for w in json.load(sys.stdin).get("workflow_runs", []): print(w["head_branch"] + "\t" + str(w.get("conclusion")))
except Exception: pass')
  runs1="$runs1
$r"
done
echo "PR, готовые к merge (CI success + mergeable):"
apic 'pulls?state=open&per_page=100' | py 'import sys,json
for p in json.load(sys.stdin): print("\t".join([str(p["number"]), p["head"]["ref"], str(p.get("draft")).lower(), str(p.get("mergeable")).lower(), p["title"]]))' | sort -n | while IFS="$(printf '\t')" read -r n br draft merge title; do
  [ -n "$n" ] || continue
  ci=$(printf '%s\n' "$runs1" | awk -F'\t' -v x="$br" '$1==x{print $2; exit}')
  [ "$ci" = "success" ] || { echo "#$n $br — CI: ${ci:-—}, пропуск"; continue; }
  if [ "$merge" = "none" ] || [ -z "$merge" ]; then
    m2=$(apic "pulls/$n" | py 'import sys,json
try: print(str(json.load(sys.stdin).get("mergeable")).lower())
except Exception: print("")')
    [ -n "$m2" ] && merge="$m2"
  fi
  [ "$merge" = "true" ] || { echo "#$n $br — mergeable=${merge:-unknown} (считается/draft/конфликт), пропуск; сначала: sh tools/prs.sh --ready-green"; continue; }
  if [ "$DO" = "--do" ]; then
    out=$(apip "pulls/$n/merge" PUT "{\"merge_method\":\"squash\",\"commit_title\":\"$title\"}")
    if [ -n "$out" ]; then echo "#$n $br — MERGED (squash)"; else echo "#$n $br — merge не удался (HTTP-код выше)"; fi
  else
    echo "#$n $br — READY → gh pr merge $n --squash --repo $REPO   (или sh tools/merge-ready.sh --do)"
  fi
done
