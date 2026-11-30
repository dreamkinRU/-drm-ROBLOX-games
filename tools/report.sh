#!/bin/sh
# report.sh — недельный отчёт по студии (локально: sh tools/report.sh; в CI weekly.yml → issue)
REPO="dreamkinRU/-drm-ROBLOX-games"
week_ago=$(date -d '7 days ago' +%Y-%m-%d 2>/dev/null || date -v-7d +%Y-%m-%d)
echo "## Отчёт $(date +%Y-%m-%d) (неделя с $week_ago)"
echo
echo "- Игровых веток: $(git ls-remote --heads origin 'vibe/g*' 2>/dev/null | wc -l | tr -d ' ')"
echo "- Открытых PR: $(gh api "repos/$REPO/pulls?state=open&per_page=100" --jq 'length' 2>/dev/null)"
merged=$(gh api "repos/$REPO/pulls?state=closed&per_page=100&sort=updated&direction=desc" --jq --arg w "$week_ago" '[.[] | select(.merged_at != null and .merged_at >= $w)] | length' 2>/dev/null)
echo "- Смержено PR за неделю: ${merged:-0}"
runs=$(gh api "repos/$REPO/actions/runs?per_page=100&created=%3E%3D$week_ago" --jq '[.workflow_runs[]] | length' 2>/dev/null)
fails=$(gh api "repos/$REPO/actions/runs?per_page=100&created=%3E%3D$week_ago" --jq '[.workflow_runs[] | select(.conclusion=="failure")] | length' 2>/dev/null)
echo "- Запусков CI за неделю: ${runs:-0}, из них красных: ${fails:-0}"
echo "- Открытых issues: $(gh api "repos/$REPO/issues?state=open&per_page=100" --jq '[.[] | select(.pull_request == null)] | length' 2>/dev/null)"
echo
echo "### Игры (CI головы ветки)"
git ls-remote --heads origin 'vibe/g*' 2>/dev/null | awk '{print $2}' | sed 's|refs/heads/||' | sort | while read -r b; do
  sha=$(gh api "repos/$REPO/branches/$b" --jq '.commit.sha' 2>/dev/null)
  ci=$(gh api "repos/$REPO/commits/$sha/check-runs?per_page=3" --jq '.check_runs[0].conclusion // "—"' 2>/dev/null)
  echo "- $b — CI: $ci"
done
echo
echo "### GO/NO-GO к публикации (publish-status --fast)"
sh "$(dirname "$0")/publish-status.sh" --fast 2>/dev/null || echo "— (нет gh auth)"
