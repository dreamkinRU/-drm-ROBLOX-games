# Запуск на Windows (двойной клик)

В корне репозитория `G:\Mega\git\-drm-ROBLOX-games` (ветка `vibe/studio-panel-2fbc9b`):

- **`tools\update.bat`** — обновление: `git fetch` + `pull --ff-only` текущего репо и всех проектов в `G:\Mega\git` (только получение, push никогда). Папка задаётся переменной `DRM_ROOT` (по умолчанию `G:\Mega\git`).
- **`tools\start.bat`** — панель: генерирует `studio.html` (`sh tools/studio.sh`) и открывает в браузере. Нужен Git Bash в PATH. Тема светлая/тёмная — кнопкой в панели.

Консольные варианты (из Git Bash): `sh tools/projects.sh` (обзор), `sh tools/sync.sh` (синк, `--clone-missing` — доклонировать), `sh tools/check.sh` (PR/CI/QA), `sh tools/studio.sh` (панель).

Важно: синк только на получение; секреты — только в env/secret store, не в репо; ветка `vibe/multi-project-sync-2fbc9b` (PR #11) заморожена — не пушим.
