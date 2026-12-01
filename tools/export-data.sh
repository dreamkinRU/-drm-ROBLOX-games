#!/bin/sh
# export-data.sh — дамп данных панели в panel-data.json (ветки+даты, PR, CI runs, issues, generated_at).
# CI (nightly.yml) кладёт его в ветку gh-pages; панель читает: git show refs/remotes/origin/gh-pages:panel-data.json
# — т.е. PR/CI работают даже когда api.github.com недоступен (чистый git-протокол).
# Локально: sh tools/export-data.sh > panel-data.json
REPO="dreamkinRU/-drm-ROBLOX-games"
. "$(dirname "$0")/ghapi.sh"
echo '{'
printf '"generated_at": "%s",\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf '"branches": ['
first=1
for b in $(apic 'branches?per_page=100' | py 'import sys,json
try:
    for b in json.load(sys.stdin):
        if b["name"].startswith("vibe/g"): print(b["name"])
except Exception: pass'); do
  [ $first -eq 0 ] && printf ','
  first=0
  info=$(apic "branches/$b" | py 'import sys,json
try:
    c=json.load(sys.stdin)["commit"]; print(c["sha"] + "\t" + (c.get("commit",{}).get("committer",{}) or {}).get("date",""))
except Exception: print("\t")')
  sha=${info%%	*}; dt=${info#*	}
  printf '{"name":"%s","sha":"%s","date":"%s"}' "$b" "$sha" "$dt"
done
printf '],\n'
printf '"prs": '
apic 'pulls?state=open&per_page=100' | py 'import sys,json
try: print(json.dumps([{"head":p["head"]["ref"],"number":p["number"],"title":p["title"],"draft":p.get("draft")} for p in json.load(sys.stdin)]))
except Exception: print("[]")'
printf ',\n"runs": '
apic 'actions/runs?per_page=100' | py 'import sys,json
try: print(json.dumps([{"branch":w["head_branch"],"conclusion":w.get("conclusion"),"url":w["html_url"]} for w in json.load(sys.stdin).get("workflow_runs",[])]))
except Exception: print("[]")'
printf ',\n"issues": '
apic 'issues?state=open&per_page=20' | py 'import sys,json
try: print(json.dumps([{"number":i["number"],"title":i["title"],"url":i["html_url"]} for i in json.load(sys.stdin) if "pull_request" not in i]))
except Exception: print("[]")'
echo '}'
