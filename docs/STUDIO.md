# Студийная панель — запуск и обновление (Windows)

Продукт: **панель управления Roblox-играми этого репо** (g01–g10, ветки `vibe/gXX-...-adb8c0`). Панель игровая — карточки по играм, а не по репозиториям. Она живёт на ветке `vibe/studio-panel-2fbc9b`.

## Двойной клик (в корне репо `G:\Mega\git\-drm-ROBLOX-games`)
- **`tools\start.bat`** — генерирует `studio.html` и открывает в браузере. Сам ищет `sh.exe` из Git for Windows: сначала в PATH, затем стандартные пути (`%ProgramFiles%\Git\bin`, `%ProgramFiles(x86)%\Git\bin`, `%LOCALAPPDATA%\Programs\Git\bin`) и по пути установленного `git`. Если Git for Windows не найден — понятная инструкция, панель не запустится. Тема светлая/тёмная — кнопкой в шапке панели (запоминается).
- **`tools\update.bat`** — обновление **только этого репозитория** (`-drm-ROBLOX-games`): `git fetch` + `pull --ff-only` текущей ветки. **Только получение, push никогда.** Соседние папки в `G:\Mega\git` не трогает — панель работает с играми этого репо.

## Консольные варианты (Git Bash)
- `sh tools/studio.sh [out.html]` — ручная генерация панели из Git Bash (по умолчанию `studio.html` в текущей папке). Для данных веток/PR/CI нужен `gh` в PATH; без него панель всё равно соберётся, но remote-данные будут пустыми.
- `sh tools/studio.sh --watch 60` — watch-режим: панель перегенерируется каждые 60 сек. На Windows: `tools\start.bat watch 60`.
- В карточках игр: подсказка «следующий шаг» (CI красный / ID монетизации = 0 / PR green → merge) и, при наличии `ROBLOX_CLOUD_KEY` + `ROBLOX_UNIVERSE_MAP` в env, топ лидерборда `LB_<slug>` из Open Cloud.
- Остальная автоматизация: `sh tools/qa-all.sh` (QA всех веток), `sh tools/publish-check.sh <ветка>` (GO/NO-GO), `sh tools/publish-status.sh [--fast]` (GO/NO-GO по всем играм сразу), `tools\status.bat` / `sh tools/status.sh` (PR + GO/NO-GO одной командой, только чтение), `sh tools/opencloud.sh ver <slug>` (последние версии плейса), `sh tools/prs.sh [--ready-green]` (конвейер PR), `sh tools/opencloud.sh frenzy|lb <slug>` (события/лидерборд через Open Cloud), `tools\schedule-update.bat` (ежедневный update.bat в планировщике). Подробно — docs/STEPS.md §7.
- Планировщик снимков статуса: `tools\schedule-update.bat status [HH:MM]` — ежедневно `tools\status-log.bat` дописывает PR + GO/NO-GO в `logs\status.log`.
- Per-game публикация апдейтов и снятие с публикации (Open Cloud): `tools\publish.bat g01` / `tools\publish.bat g01 unpublish` или `sh tools/opencloud.sh publish|unpublish g01`; расписание — `tools\schedule-update.bat publish g01 [HH:MM]`. Первая публикация — вручную в Studio (см. `docs/PUBLISH.md` на ветке игры).
- Версия панели: `build <sha>` + время сборки — в шапке/подвале `studio.html` и в шапке `game-<slug>.html`; `start.bat` открывает с cache-bust (`studio.html?v=<sha>.<rand>`).
- Troubleshooting: браузер пишет «не удалось найти studio.html?v=…» — так не должно быть после волны 19: start.bat открывает `studio-v<sha>.html`. «Генерация панели…» и тишина — фикс в волне 18 (таймаут curl 15с), в консоли видно «API: gh|curl · веток: N» и «rate limit (core): N/60». PR/CI пустые при api=curl и rate limit исчерпан — выполни `tools\setenv-token.bat` (PAT read-only в env DRM_GH_TOKEN) или установи gh.
- `sh tools/check.sh` — быстрый статус этого репо: ветки, PR, последние CI, локальный lua QA.

## Что показывает панель
- KPI: игр 10, открытые PR, зелёные CI, Earned Robux (прочерк до подключения метрик).
- Карточка каждой игры g01–g10: название/жанр, ветка, PR №, последний CI (цветом), локальный синк (ahead/behind относительно origin через `DRM_ROOT`), ссылки на ветку и `docs/PUBLISH.md`.
- Встроенные **пошаговые инструкции** (спойлеры прямо в панели: установка, ежедневный старт, работа над игрой, публикация в Roblox, обновление, правила) — подробнее в docs/STEPS.md.
- Чек-лист ручных шагов владельца: ID Game Pass/Dev Products в Creator Dashboard, Play Solo, Publish to Roblox, иконка/превью, реклама, DevEx.
- D1/D7/конверсия — прочерки, пока метрики не заведены вручную в Creator Hub → Analytics.

## Границы автоматизации (и это нормально)
Автоматизировано: мониторинг веток/PR/CI, QA (lua), secret-scan, обновление репо (pull-only), генерация панели. Всегда руками владельца: публикация в Roblox из Studio, настройка монетизации в Creator Dashboard, реклама, DevEx, модерация.

## Правила
- Синк только на получение (fetch + pull --ff-only), push — только вручную и только в `-drm-ROBLOX-games`.
- Секреты (.ROBLOSECURITY, API-ключи) — только в env/secret store, никогда в репо; CI это сканирует.
- Ветка `vibe/multi-project-sync-2fbc9b` (PR #11 — эксперимент с multi-repo синком) **заморожена, не пушим**. Она не часть продукта.
