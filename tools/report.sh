#!/bin/sh
# report.sh — недельный отчёт по студии (локально: sh tools/report.sh; в CI weekly.yml → issue)
REPO="dreamkinRU/-drm-ROBLOX-games"
. "$(dirname "$0")/ghapi.sh"
week_ago=$(date -d '7 days ago' +%Y-%m-%d 2>/dev/null || date -v-7d +%Y-%m-%d)
echo "## Отчёт $(date +%Y-%m-%d) (неделя с $week_ago)"
echo
echo "- Игровых веток: $(git ls-remote --heads origin 'vibe/g*' 2>/dev/null | wc -l | tr -d ' ')"
echo "- Открытых PR: $(apic 'pulls?state=open&per_page=100' | py 'import sys,json; print(len(json.load(sys.stdin)))')"
merged=$(apic 'pulls?state=closed&per_page=100&sort=updated&direction=desc' | py 'import sys,json
w=sys.argv[1]
print(len([p for p in json.load(sys.stdin) if p.get("merged_at") and p["merged_at"] >= w]))' "$week_ago")
echo "- Смержено PR за неделю: ${merged:-0}"
runs=$(apic "actions/runs?per_page=100&created=%3E%3D$week_ago" | py 'import sys,json; print(len(json.load(sys.stdin).get("workflow_runs",[])))')
fails=$(apic "actions/runs?per_page=100&created=%3E%3D$week_ago" | py 'import sys,json; print(len([w for w in json.load(sys.stdin).get("workflow_runs",[]) if w.get("conclusion")=="failure"]))')
echo "- Запусков CI за неделю: ${runs:-0}, из них красных: ${fails:-0}"
echo "- Открытых issues: $(apic 'issues?state=open&per_page=100' | py 'import sys,json; print(len([i for i in json.load(sys.stdin) if "pull_request" not in i]))')"
echo
echo "### Игры (CI головы ветки)"
git ls-remote --heads origin 'vibe/g*' 2>/dev/null | awk '{print $2}' | sed 's|refs/heads/||' | sort | while read -r b; do
  sha=$(apic "branches/$b" | py 'import sys,json
try: print(json.load(sys.stdin)["commit"]["sha"])
except Exception: print("")')
  ci=$(apic "commits/$sha/check-runs?per_page=3" | py 'import sys,json
try: print(json.load(sys.stdin)["check_runs"][0]["conclusion"] or "—")
except Exception: print("—")')
  echo "- $b — CI: $ci"
done
echo
echo "### GO/NO-GO к публикации (publish-status --fast)"
sh "$(dirname "$0")/publish-status.sh" --fast 2>/dev/null || echo "— (нет gh auth)"
