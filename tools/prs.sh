#!/bin/sh
# prs.sh — конвейер PR этого репо: таблица открытых PR + CI головы ветки.
#   sh tools/prs.sh                — отчёт
#   sh tools/prs.sh --ready-green  — дополнительно: у зелёных (CI success) и mergeable draft-PR снять draft (gh pr ready)
REPO="dreamkinRU/-drm-ROBLOX-games"
. "$(dirname "$0")/ghapi.sh"
READY=${1:-}
apic 'pulls?state=open&per_page=100' | py 'import sys,json
for p in json.load(sys.stdin): print("\t".join([str(p["number"]), p["head"]["ref"], str(p.get("draft")), str(p.get("mergeable")), p["title"]]))' | sort -n | while IFS="$(printf '\t')" read -r n br draft merge title; do
  [ -n "$n" ] || continue
  sha=$(apic "pulls/$n" | py 'import sys,json
try: print(json.load(sys.stdin)["head"]["sha"])
except Exception: print("")')
  ci=$(apic "commits/$sha/check-runs?per_page=5" | py 'import sys,json
try: print(json.load(sys.stdin)["check_runs"][0]["conclusion"])
except Exception: print("")')
  ci=${ci:-—}
  printf "#%-3s %-34s CI:%-10s draft:%-5s mergeable:%-5s %s\n" "$n" "$br" "$ci" "$draft" "$merge" "$title"
  if [ "$READY" = "--ready-green" ] && [ "$ci" = "success" ] && [ "$draft" = "true" ] && [ "$merge" = "true" ]; then
    if [ "$GH_SRC" != "gh" ]; then echo "     → --ready-green требует gh (мутация API), пропуск в режиме $GH_SRC"
    elif gh pr ready "$n" --repo "$REPO" 2>/dev/null; then echo "     → draft снят (CI green + mergeable), дальше merge вручную после review"; fi
  fi
done
