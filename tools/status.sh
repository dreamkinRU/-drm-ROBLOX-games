#!/bin/sh
# status.sh — быстрый статус студии одним запуском: PR-таблица + GO/NO-GO по всем играм (--fast).
# Только чтение через gh api, без pull/push. Обновление веток — отдельно: start.bat.
# Использование: sh tools/status.sh   (Windows: start.bat в корне — панель)
SELF=$(cd "$(dirname "$0")/.." && pwd)
echo "== PR (открытые) =="
sh "$SELF/tools/prs.sh" 2>/dev/null || echo "(prs.sh: нет gh — выполни gh auth login)"
echo
echo "== publish-status --fast (GO/NO-GO по всем vibe/g*) =="
sh "$SELF/tools/publish-status.sh" --fast
