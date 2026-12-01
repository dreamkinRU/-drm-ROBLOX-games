#!/bin/sh
# export-data.sh [files] — дамп данных панели.
#   без аргументов: panel-data.json в stdout
#   files: пишет panel-data.json + panel-data.tsv в текущую папку (TSV парсится через awk — без python)
# CI (nightly.yml) кладёт оба файла в ветку gh-pages; панель читает через git show refs/remotes/origin/gh-pages:panel-data.{json,tsv}
# runs: глобальная страница per_page=100 + per-branch (actions/runs?branch=<ветка>&per_page=5)
#        для каждой vibe/g* — полный снапшот CI (все игровые ветки, не только попавшие в первую страницу)
REPO="dreamkinRU/-drm-ROBLOX-games"
. "$(dirname "$0")/ghapi.sh"
mode=${1:-stdout}
tsv=$(mktemp 2>/dev/null || echo /tmp/panel-data.$$.tsv)
{
  printf 'meta\tgenerated_at\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  GAMES=$(apic 'branches?per_page=100' | py 'import sys,json
try:
    for b in json.load(sys.stdin):
        if b["name"].startswith("vibe/g"): print(b["name"])
except Exception: pass')
  for b in $GAMES; do
    info=$(apic "branches/$b" | py 'import sys,json
try:
    c=json.load(sys.stdin)["commit"]; print(c["sha"] + "\t" + (c.get("commit",{}).get("committer",{}) or {}).get("date",""))
except Exception: print("\t")')
    sha=${info%%	*}; dt=${info#*	}
    printf 'branch\t%s\t%s\t%s\n' "$b" "$sha" "$dt"
  done
  apic 'pulls?state=open&per_page=100' | py 'import sys,json
try:
    for p in json.load(sys.stdin): print("pr\t" + p["head"]["ref"] + "\t" + str(p["number"]) + "\t" + p["title"].replace("\t"," ").replace("\n"," "))
except Exception: pass'
  apic 'actions/runs?per_page=100' | py 'import sys,json
try:
    for w in json.load(sys.stdin).get("workflow_runs", []): print("run\t" + w["head_branch"] + "\t" + str(w.get("conclusion")) + "\t" + w["html_url"])
except Exception: pass'
  for b in $GAMES; do
    apic "actions/runs?branch=$b&per_page=5" | py 'import sys,json
try:
    for w in json.load(sys.stdin).get("workflow_runs", []): print("run\t" + w["head_branch"] + "\t" + str(w.get("conclusion")) + "\t" + w["html_url"])
except Exception: pass'
  done
  apic 'issues?state=open&per_page=20' | py 'import sys,json
try:
    for i in json.load(sys.stdin):
        if "pull_request" not in i: print("issue\t" + str(i["number"]) + "\t" + i["title"].replace("\t"," ").replace("\n"," ") + "\t" + i["html_url"])
except Exception: pass'
} > "$tsv"
json=$(py 'import sys,json
rows=[l.rstrip("\n").split("\t") for l in open(sys.argv[1], encoding="utf-8")]
d={"generated_at":"","branches":[],"prs":[],"runs":[],"issues":[]}
for r in rows:
    if r[0]=="meta": d["generated_at"]=r[2]
    elif r[0]=="branch": d["branches"].append({"name":r[1],"sha":r[2],"date":r[3]})
    elif r[0]=="pr": d["prs"].append({"head":r[1],"number":int(r[2]),"title":r[3]})
    elif r[0]=="run": d["runs"].append({"branch":r[1],"conclusion":(r[2] if r[2]!="None" else None),"url":r[3]})
    elif r[0]=="issue": d["issues"].append({"number":int(r[1]),"title":r[2],"url":r[3]})
print(json.dumps(d, ensure_ascii=False, indent=1))' "$tsv")
if [ "$mode" = "files" ]; then
  printf '%s\n' "$json" > panel-data.json
  mv "$tsv" panel-data.tsv
  echo "written: panel-data.json panel-data.tsv"
else
  printf '%s\n' "$json"
  rm -f "$tsv"
fi
