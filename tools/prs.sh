#!/bin/sh
# prs.sh — конвейер PR этого репо: таблица открытых PR + CI головы ветки.
#   sh tools/prs.sh                — отчёт
#   sh tools/prs.sh --ready-green  — дополнительно: у зелёных (CI success) и mergeable draft-PR снять draft (gh pr ready)
REPO="dreamkinRU/-drm-ROBLOX-games"
READY=${1:-}
gh pr list --repo "$REPO" --state open --json number,headRefName,title,isDraft,mergeable --jq '.[] | [.number,.headRefName,.isDraft,.mergeable,.title] | @tsv' 2>/dev/null | sort -n | while IFS="$(printf '\t')" read -r n br draft merge title; do
  [ -n "$n" ] || continue
  sha=$(gh api "repos/$REPO/pulls/$n" --jq '.head.sha' 2>/dev/null)
  ci=$(gh api "repos/$REPO/commits/$sha/check-runs?per_page=5" --jq '.check_runs[0].conclusion' 2>/dev/null)
  ci=${ci:-—}
  printf "#%-3s %-34s CI:%-10s draft:%-5s mergeable:%-5s %s\n" "$n" "$br" "$ci" "$draft" "$merge" "$title"
  if [ "$READY" = "--ready-green" ] && [ "$ci" = "success" ] && [ "$draft" = "true" ] && [ "$merge" = "true" ]; then
    if gh pr ready "$n" --repo "$REPO" 2>/dev/null; then echo "     → draft снят (CI green + mergeable), дальше merge вручную после review"; fi
  fi
done
