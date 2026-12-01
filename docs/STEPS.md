# Пошаговые инструкции — Roblox-студия (Windows)

Все шаги — для машины владельца. Repo: `G:\Mega\git\-drm-ROBLOX-games`.
Панель: ветка `vibe/studio-panel-2fbc9b`. Игры: ветки `vibe/g01…g10-…-adb8c0` + draft PR #1–#10 (PR #1 = g01 … PR #10 = g10).

## 0. Что установить один раз
- **Git for Windows** (дает `git` и Git Bash со `sh.exe`; `start.bat` найдет `sh.exe` сам).
- **GitHub CLI `gh`** + авторизация: `gh auth login` (иначе в панели не будет данных PR/CI).
- **Python 3** — для локального lua QA (`python3 tools/lua_check.py src/*.lua`).
- **Roblox Studio** + аккаунт владельца (публикация идет только с него).
- Браузер — для панели `studio.html` и Creator Dashboard.

## 1. Ежедневный старт
```bat
cd G:\Mega\git\-drm-ROBLOX-games
git checkout vibe/studio-panel-2fbc9b
tools\update.bat        rem fetch + pull --ff-only, ТОЛЬКО этот репо, без push
tools\start.bat         rem генерирует studio.html и открывает в браузере
```
- В панели: KPI, карточки игр g01–g10 (ветка, PR №, статус CI, локальный синк ahead/behind), чек-лист ручных шагов владельца. Тема светлая/тёмная — кнопкой в шапке.
- Быстрый статус в консоли (Git Bash): `sh tools/check.sh` — ветки, открытые PR, последние CI, локальный lua QA.

## 2. Работа над игрой (на примере g01 — Звёздная кузня)
```bat
cd G:\Mega\git\-drm-ROBLOX-games
git fetch origin
git checkout vibe/g01-star-forge-adb8c0
tools\update.bat
```
- Что править: `src/Game.lua` (логика игры, магазин, `Core.PassId`, `PROD_COINS`/`PROD_PACK`), `src/Core.lua` (DataStore, ремоуты, leaderstats), `src/Pro.lua` (квесты, значки, лидерборд), `src/Admin.lua` (чат-команды `!give/!reset/!event/!save`), `src/ClientUI.lua` (HUD), `docs/ROADMAP.md`, `docs/IDEAS.md` (лог экспериментов/идей для монетизации).
- Локальный QA перед пушем: `python3 tools/lua_check.py src/*.lua` (в Git Bash: `sh -c "python3 tools/lua_check.py src/*.lua"`).
- Коммит и пуш:
```bat
git add -A
git commit -m "feat(g01): что сделано"
git push origin vibe/g01-star-forge-adb8c0
```
- CI: вкладка Actions на GitHub или `gh run list --repo dreamkinRU/-drm-ROBLOX-games`. Жди зелёный (secret-scan + lua QA + структура).
- PR #1 (draft, ветка игры → main): review → merge, либо оставить draft.

Таблица: g01 PR#1, g02 PR#2, … g10 PR#10; ветка игры `vibe/gXX-<slug>-adb8c0`.

## 3. Публикация игры в Roblox — ТОЛЬКО руками владельца
Полный чек-лист лежит на ветке каждой игры: `docs/PUBLISH.md`. Кратко:
1. **ID монетизации** (Creator Dashboard → игра): создать Game Pass «x2 навсегда» (199 R$) → ID в `src/Game.lua` в `Core.PassId`; Developer Products (напр. «+1 000 монет» 99 R$, «Стартовый пак +10 000» 299 R$) → ID в `PROD_COINS` / `PROD_PACK`; значки → `BADGES.*` в `src/Pro.lua`. Пока ID = 0, игра работает, покупки — заглушки.
2. **Roblox Studio**: вставить скрипты по местам — `src/Core.lua` → ReplicatedStorage (ModuleScript), `src/ClientUI.lua` → StarterPlayerScripts (LocalScript), `src/Game.lua` → ServerScriptService (Script); остальные — по README игры. Создать объекты мира (Checkpoints/Finish и т.п.).
3. **Play Solo**: нет ошибок в консоли, покупки обёрнуты в pcall, save/load через DataStore `Game_<slug>` работает.
4. **Публикация**: File → Publish to Roblox → Playable, цена 0, uncopylocked. Configure → Icon (icon.png) + 3 Thumbnails.
5. **Реклама**: Sponsored Experience, 100–500 R$ (бюджет $100/игра — см. BUDGET.md).
6. **Метрики** (Creator Hub → Analytics): цели D1 ≥ 30–40%, D7 ≥ 20%, конверсия покупок 2–5%, Earned Robux.
7. **DevEx (вывод денег)**: при 30 000+ Earned Robux, возраст 18+, верификация, форма W-9/W-8, Creator Hub → Finances → Cash Out. Только владелец, раз в месяц.
8. После публикации: отметь в панели/BOARD.md, PR игры (#1–#10) → review → merge в main.

## 4. Панель управления (Studio Panel)
- `tools\start.bat` — двойной клик: генерация `studio.html` + открытие в браузере.
- `sh tools/studio.sh [out.html]` — ручная генерация из Git Bash.
- Данные: ветки/PR/CI — через `gh` (нужен `gh auth login`), локальный синк — git в `DRM_ROOT` (по умолчанию `G:\Mega\git`). Без `gh` панель соберётся, но remote-данные будут пустыми.

## 5. Обновление
- `tools\update.bat` — обновляет **только** `-drm-ROBLOX-games`: `git fetch` + `git pull --ff-only` текущей ветки. Push — никогда автоматически. Соседние папки не трогает.


## 7. Автоматизация (все команды — из корня репо на ветке `vibe/studio-panel-2fbc9b`, Git Bash)
- `sh tools/qa-all.sh` — QA всех 10 игровых веток сразу (lua block-balance + secret-scan), таблица статусов, без пуша.
- `sh tools/publish-check.sh vibe/gXX-...-adb8c0` — pre-publish gate: GO/NO-GO (секреты, lua QA, CI ветки, ID=0 warning, PUBLISH.md). Без аргумента — текущая ветка.
- `sh tools/prs.sh` — таблица открытых PR #1–#10 с CI головы; `sh tools/prs.sh --ready-green` — у зелёных mergeable draft-PR снимает draft (`gh pr ready`), merge — вручную после review.
- `sh tools/studio.sh --watch 60` — панель перегенерируется каждые 60 сек; на Windows: `tools\start.bat watch 60`.
- `tools\schedule-update.bat` — планировщик Windows: `update.bat` (pull-only) ежедневно в 09:00; `tools\schedule-update.bat remove` — удалить; `tools\schedule-update.bat 08:30` — другое время.
- Open Cloud (легально, ключ только в env, никогда в репо):
  - `set ROBLOX_CLOUD_KEY=<твой ключ Open Cloud>` (в env машины, не в репо)
  - `set ROBLOX_UNIVERSE_MAP=g01=<universeId>;g02=<universeId>;...` (ID — после публикации: Creator Dashboard → Game Settings)
  - `sh tools/opencloud.sh frenzy g01 60` — ServerFrenzy x10 на 60 сек на ВСЕХ серверах игры g01 (topic `drm/events`, подписка в конце `src/Game.lua` каждой игры)
  - `sh tools/opencloud.sh lb g01 10` — топ-10 лидерборда `LB_g01`; при наличии ключа топ-1 попадает в карточку игры в панели.
  - `sh tools/opencloud.sh stats g01` — мета-статы игры (joins/peak/coins_online) из DataStore; `sh tools/opencloud.sh backup g01` — бэкап лидерборда + мета в JSON (`~/drm-backups`). При наличии ключа мета и топ LB попадают прямо в карточки панели.
- `sh tools/ci-watch.sh 60` — локальный мониторинг CI: при новом падении — вывод + toast-уведомление на Windows.
- `sh tools/lint-lua.sh src/*.lua` — анти-эксплойт линтер (запрет getfenv/setfenv/loadstring, WARN на OnServerEvent/OnServerInvoke без валидации); тот же линтер добавлен в CI всех игровых веток.
- `sh tools/new-game.sh g11 "Название" "жанр"` — новая игра из шаблона g01: ветка `vibe/g11-<slug>-adb8c0` + draft PR одной командой (`--dry` — без push). Панель подхватит новую ветку сама.
- `tools\all.bat` — один клик на Windows: update (pull-only) → qa-all → prs → publish-check → панель watch.
- `tools\schedule-update.bat panel 60` — панель в watch-режиме при логине (ONLOGON); `remove` удаляет задание update.
- Live-ops через Open Cloud (H): `sh tools/opencloud.sh notice g01 "Текст объявления"` — всем игрокам; `sh tools/opencloud.sh config g01 '{"frenzyMult":15}'` — конфиг в рантайм (множитель frenzy); расписание: `tools\schedule-update.bat frenzy g01 20:00 60` (ежедневно в 20:00 ServerFrenzy на 60с), разово: `tools\frenzy.bat g01 60`.
- A/B и телеметрия (I/K): игра сама считает покупки по продуктам (`ab_buys_*`), промокод дня (`day_code`), анти-cheat флаги (`flags`) и пишет в `meta` — панель и `opencloud.sh stats g01` показывают всё это.
- Панель v2 (J): карточка игры → кнопка «Игра →» ведёт на `game-<slug>.html` (топ-10 лидерборда, мета-статы, чек-лист публикации, ввод денег и автоматический ROI в localStorage).
- Волна 8: импорт в Studio одной кнопкой через Rojo — на ветке игры лежит `default.project.json`; в Studio (плагин Rojo) открыть его → Sync, скрипты встанут сами. CI валидирует JSON. Подробно — §0 в `docs/PUBLISH.md` на ветке игры.
- Волна 9: `sh tools/publish-status.sh [--fast]` — GO/NO-GO сразу по всем играм (в панели бейдж «публикация» в карточке); монетизация — `docs/MONETIZATION.md` (журнал экспериментов, ввод денег на странице игры, ROI портфеля в KPI); `opencloud.sh backup` теперь чистит старые бэкапы (хранятся последние 30 на игру, `DRM_BACKUP_KEEP`).
- Волна 10: `tools\status.bat` (или `sh tools/status.sh`) — одним кликом PR-таблица + GO/NO-GO по всем играм, без pull/push; в панели KPI «публикация GO»; `tools\all.bat` теперь 6 шагов: update → qa-all → prs → publish-check → publish-status --fast → панель watch; nightly CI проверяет синтаксис всех `tools/*.sh`.
- Волна 11: на странице игры (`game-<slug>.html`) при наличии `ROBLOX_CLOUD_KEY` видны блок «A/B покупки» (ab_buys_* из meta) и версия плейса — `sh tools/opencloud.sh ver g01`; еженедельный отчёт (weekly.yml → issue) теперь включает таблицу GO/NO-GO (`sh tools/report.sh`).
- Волна 12: в карточках панели чип «статус» (ок/CI красный/NO-GO/нет PR) и дата последнего коммита; `sh tools/publish-status.sh --fast` — колонка COMMIT; `tools\schedule-update.bat status 09:30` — ежедневный снимок статуса в `logs\status.log`; nightly-отчёт (артефакт + gh-pages) включает GO/NO-GO.
- Волна 13: per-game публикация апдейтов и снятие с публикации — `sh tools/opencloud.sh publish g01` / `unpublish g01` (Open Cloud; нужен ключ со scope place publish + `place-g01.rbxl` в корне ветки), на Windows `tools\publish.bat g01 [unpublish]`, расписание `tools\schedule-update.bat publish g01 04:30`. Первая публикация игры — вручную в Studio (Rojo Sync → Publish to Roblox).
- Волна 14: версионность панели — в шапке и подвале `studio.html` (и в шапке `game-<slug>.html`) видно `build <короткий sha коммита>` и время сборки; `start.bat` открывает страницу с cache-bust `?v=<sha>.<rand>`. Сверяй build с `git rev-parse --short HEAD` после `tools\update.bat` — если не сменился, страница старая (тогда Ctrl+F5).
- Волна 15: если счётчики PR/CI = 0, а build свежий — значит gh не авторизован на машине: в панели красный баннер, `start.bat` печатает «ОШИБКА: gh не авторизован». Лечение: `gh auth login` + gh в PATH; игры при этом берутся из локального git.
- Волна 16 (Windows 10, «gh» не найден): установи GitHub CLI — в cmd/PowerShell выполни `winget install --id GitHub.cli -e --accept-source-agreements --accept-package-agreements` (если winget нет — App Installer из Microsoft Store, или msi с cli.github.com). Затем открой НОВОЕ окно терминала, пройди авторизацию gh и проверь `gh auth status`. Наши .bat сами подхватят gh.exe из `C:\ProgramFiles\GitHub CLI` даже без обновления PATH сессии.
- Волна 17: GitHub CLI (gh) больше НЕ обязателен — есть `C:\Program Files\Git` + встроенный curl Windows 10, панель ходит в api.github.com сама (публичный репо, без токена, кэш 300с, лимит 60 запросов/ч). В консоли/подвале видно `api=gh` или `api=curl`. gh нужен только для `--ready-green` (мутация PR) и чтобы поднять лимит до 5000/ч — тогда ставь winget GitHub.cli + авторизация.
- Волна 18: если после строки «Генерация панели…» долго ничего не происходит — раньше curl мог ждать сеть бесконечно; теперь таймаут 15с на запрос (в ghapi.sh), кэш API 600с, и в консоли сразу видно «API: curl · веток: 10 · кэш: …».
- Волна 19: браузер открывает `studio-v<sha>.html` (версионная копия, query-string в cmd не работает). Если в curl-режиме PR/CI = 0 — смотри строку «rate limit (core): N/60» в консоли: без токена лимит 60/ч; создай read-only PAT и выполни `tools\setenv-token.bat`, открой новое окно терминала — лимит станет 5000/ч. Токен только в env, не в репо.
- Волна 20: панель читает ветки/даты/файлы из локального git после `tools\update.bat` (API тратится только на PR/CI/issues — ~4 запроса). Если API недоступен (rate limit): карточки и даты всё равно заполнены, PR/CI = «—», бейдж публикации «GO?», красный баннер с причиной. PAT: `tools\setenv-token.bat`.
- Волна 21: «очень долгий запуск» лечится таймаутами: git-операции abort-ятся если сеть медленнее 1 байт/8с, curl ждёт максимум 3+10с на запрос; в консоли видно каждый «→ api …» и итоговое время генерации. Если github.com с машины недоступен — ветки/даты всё равно из локального git после update.bat.
- Волна 22: если в консоли start.bat видишь «→ api contents/... vibe/gXX» на каждую игру — значит локальные refs веток отсутствуют: выполни `tools\update.bat` (теперь fetch всех веток `+refs/heads/*:refs/remotes/origin/*`), после этого per-game данные берутся из локального git без API. Build в панели теперь совпадает с именем открытого файла studio-v<sha>.html.
- Волна 23: если PR/CI = 0 в curl-режиме — смотри в консоли строки «api … → HTTP …»: 403 → нужен PAT (`tools\setenv-token.bat`) или gh; 000 → api.github.com заблокирован с машины (проверь `curl -s -o /dev/null -w "%{http_code}" https://api.github.com` в cmd), тогда панель работает на локальном git + 4 запросах, PR/CI будут «—».
- Волна 24: если api.github.com недоступен (HTTP 000) — панель берёт PR/CI/даты из `panel-data.json` в ветке gh-pages (обновляется nightly в 03:00, ручной запуск — Actions → nightly → Run). После `tools\update.bat` файл уже локально: refs/remotes/origin/gh-pages.
- Волна 25: ветка gh-pages уже существует с panel-data.json — после `tools\update.bat` панель подхватит PR/CI оттуда через git (без api.github.com и без gh). Если баннер всё ещё красный — проверь HTTP-коды в консоли: 403 → `tools\setenv-token.bat`; 000 → api.github.com заблокирован, тогда gh-pages — основной источник (обновление nightly 03:00 UTC).
- Волна 26: при PR/CI = 0 в curl-режиме смотри консоль: если видишь «gh-pages panel-data.json подтянут через git fetch» — данные пошли через git; если нет и HTTP 000 — api.github.com заблокирован, и панель живёт на gh-pages (нужен update.bat, чтобы стянуть ветку). HTTP 401 — токен из setenv-token.bat невалидный, перевыпусти.
- Волна 27–29: токен: env DRM_GH_TOKEN или ~/.ghrules.txt (читается автоматически, не печатается). PR/CI: живой API (gh/PAT) или gh-pages panel-data.tsv/json через git. После снятия ruleset default-owner-approval PRы можно ready/merge без review; авто-merge — галка [Allow auto-merge](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings) в Settings репо.
- Волна 30: 401 больше не блокер — при отозванном PAT в env панель сама попробует PAT из ~/.ghrules.txt. Если и API недоступен — данные из gh-pages (panel-data.tsv/json) через git fetch (фолбэк FETCH_HEAD). В cmd не забывай префикс git: `git fetch origin`, потом `tools\start.bat`.
- Волна 31: в cmd кавычки для аргументов — только двойные (одинарные идут в git буквально). После update.bat стянутся ВСЕ ветки incl. gh-pages — в логе fetch будет список всех веток, не только main. start.bat увидит gh-pages и возьмёт PR/CI оттуда без API.
- Волна 32: export-data.sh собирает CI per-branch (`actions/runs?branch=…&per_page=5` для каждой vibe/g*) — снапшот в gh-pages полный, панель показывает CI 10/10 (раньше 8/10). Раздел «Ссылки» в панели: [Settings (Allow auto-merge)](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings), [Rulesets](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/rules), [Actions secrets](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/secrets/actions), [Pages](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/pages), [nightly](https://github.com/dreamkinRU/-drm-ROBLOX-games/actions/workflows/nightly.yml), [PR](https://github.com/dreamkinRU/-drm-ROBLOX-games/pulls).
- Волна 33: панель — в карточке PR → ссылка /pull/N, CI → последний run; команда публикации прямо в карточке (`tools\publish.bat g01 [unpublish]`, `sh tools/opencloud.sh ver g01`); раздел «7. Публикация и монетизация»: [Open Cloud keys](https://create.roblox.com/dashboard/credentials), [Creations](https://create.roblox.com/dashboard/creations), [DevEx](https://create.roblox.com/devex), [Rojo](https://rojo.space/docs), [Open Cloud docs](https://create.roblox.com/docs/cloud/open-cloud), список GO-игр; раздел настроек — «8».
- Волна 34: секция «CI и алерты» спрятана за кнопкой в шапке (бейдж = кол-во алертов: игры с красным CI + открытые issues; зелёный 0), панель сразу открывается на KPI и карточках; KPI «CI зелёных» остаётся в ряду KPI сверху.
- Волна 35: сортировка карточек (по умолчанию «P0 + алерты сверху»: P0 = g01/g10/g03, затем красный CI/NO-GO; ещё: по имени, по дате коммита); чек-лист публикации per game — чекбоксы секций «## N.» из docs/PUBLISH.md на game-странице (галочки в localStorage), прогресс x/N в карточке на главной; `tools\merge-ready.bat [--do]` — список/merge всех PR с CI green + mergeable (нужен gh auth или PAT); webhook-алерты при красном CI — [Actions secrets](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/secrets/actions): `DRM_ALERT_WEBHOOK` (Telegram/Discord/Slack URL) + опц. `DRM_ALERT_CHAT_ID` для Telegram.
- Волна 36: кнопка «🔄 Обновить» в шапке панели — `tools\start.bat` поднимает `tools\serve.py` на http://127.0.0.1:8377/ (loopback only, порт — env DRM_PORT); кнопка зовёт `/update` (git fetch + pull --ff-only, push никогда) и при новых коммитах `/regen` + reload самой страницы; без Python start.bat открывает `studio-v<build>.html` как раньше. Вручную: `python tools\serve.py`.
- Волна 38: если кнопка «🔄 Обновить» пишет «сервер не отвечает» — панель открыта как файл. Лечится: `tools\serve.bat` (дабл-клик; ищет python в PATH и в типовых папках установки) или `tools\start.bat` целиком. Сервер держать открытым — он на 127.0.0.1:%DRM_PORT% (по умолчанию 8377).
- Волна 39: если в шапке «ошибка: Failed to fetch · открыто: file://...» — панель открыта как файл, а не через сервер. Запусти `tools\serve.bat` (ищет python в PATH, Program Files и WindowsApps/Store) и открой http://127.0.0.1:8377/ ; лог сервера — `logs\serve.log` (start.bat печатает его при падении).
- Волна 40: если `serve.bat` не создаёт окно сервера и `logs\serve.log` пустой — скорее всего `python3` в PATH это заглушка Microsoft Store. Оба .bat теперь проверяют кандидата командой `python -c "import sys; print('OKPY')"` и ищут настоящий python в `%LOCALAPPDATA%\Programs\Python\Python3*`, `%ProgramFiles%\Python3*`, WindowsApps. При отсутствии — явное сообщение про установку с python.org.
- Волна 41: фикс «wait-serve запускался через python» — теперь `call tools\wait-serve.bat` в start.bat/serve.bat; сервер стартует как `python -u tools\serve.py` в окне с титулом drm-serve, лог — `logs\serve.log` в корне репо (не в tools\). Если окно сервера пустое — смотрите logs\serve.log в корне репо.
- Волна 42: serve.py сам пишет лог в `<корень репо>/logs/serve.log` и дублирует вывод в своё окно (drm-serve); .bat больше не используют cmd /c с redirect. В шапке панели при работе через сервер видно «сервер 127.0.0.1:8377».
- Волна 43: публикация только по кнопке. В карточке игры: «Опубликовать» / «Снять с публикации» → сервер `serve.py` → `/publish?g=g01&op=publish` → `sh tools/opencloud.sh publish g01` (нужен `ROBLOX_CLOUD_KEY` в env окна, где запущен serve.bat; иначе кнопка вернёт подсказку). Кнопка «QA» в шапке → `/qa` → `qa-all.sh`. Ничего не публикуется автоматически: CI/nightly не публикуют, расписание — только ручное.
- Волна 44: pub-кнопки в карточках — outline-стиль (не ломают ряд); тултипы: наведи на кнопку — увидишь, что она делает; после клика в тултипе и в строке статуса — результат (OK/ошибка + последняя строка вывода). QA-кнопка: тултип «что делает QA» (qa-all.sh: lua+secrets+структура).
- Волна 45: один файл — `tools\start.bat` = обновить + перезапустить сервер + открыть браузер (без лишних окон: self-copy в TEMP, kill старого по .drm-serve.pid, `start /b` скрыто, health-check, pid-файл, лог `logs\serve.log`). `tools\serve.bat` — только для отладки видимым окном. `tools\update.bat` — только pull.
- Волна 37 (фикс w36): баг cmd — `%DRM_PORT%` внутри `if (...)` раскрывался при парсинге блока до `set`, поэтому start.bat открывал `http://127.0.0.1:/`. Теперь порт считается на верхнем уровне (`PORT`, по умолчанию 8377), сервер ждём через `tools\wait-serve.bat` + `tools\ping_port.py`, при неудаче открываем `studio-v<build>.html` напрямую. `tools\__pycache__` и `*.pyc` — в .gitignore.
- Волна 7: автопубликация апдейтов через Open Cloud — после первого ручного Publish сохрани place как `place-<slug>.rbxl` в корень ветки игры, зарегистрируй ID (`tools\setenv-universe.bat g01 <universeId> <placeId>` или `sh tools/universe.sh g01 <uid> <pid>`), затем `sh tools/opencloud.sh publish g01` (ключ с скоупом place-publish). Панель: поиск по играм + пометка green+mergeable у PR.
- Волна 5: `tools\install.bat` — первичная установка на новой машине (клон → main → задания планировщика → панель); `sh tools/health.sh` — таблица здоровья всех игр (CI/PR/lua/secrets/PUBLISH); панель: секция «CI и алерты»; A/B цены: `sh tools/opencloud.sh config g01 '{"shopMult":1.2}'` — цена применяется сервером без рестарта; stale.yml — еженедельные issue на протухшие ветки.
- Волна 4: портфельный ROI на главной панели (KPI + секция «Деньги по портфелю», сумма из per-game страниц); `tools\backup-all.bat` — бэкап всех игр, `tools\schedule-update.bat backup 04:00` — nightly; `sh tools/changelog.sh g01` — release notes между тегами (тег `gXX-vN` ставит CI при merge PR игры); ci-alert шлёт webhook при наличии secret `DRM_ALERT_WEBHOOK`; nightly валидирует HTML панели; publish-check ругается на отсутствие icon.png; lint-lua: FAIL если админка без владельца.
- CI-автоматизация (`.github/workflows/`): `auto-ready.yml` — зелёный draft PR → ready + auto-merge (нужна галка [Allow auto-merge](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings) (Settings → General → Pull requests)); `nightly.yml` — ночной QA всех веток + статическая панель в ветку `gh-pages` (Pages включается в [Settings → Pages](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/pages)); `ci-alert.yml` — issue при красном CI. Schedule/workflow_run триггеры включаются после merge ветки панели в main; до этого — ручной запуск (workflow_dispatch).

## 6. Правила и запреты (обязательно)
- Секреты (`.ROBLOSECURITY`, API-ключи, пароли) — только в env / OS secret store, **никогда в репо** (CI сканирует `*.lua/*.py/*.yml`).
- Никакой cookie-автоматизации Roblox (логин/публикация через cookie) — бан аккаунта и потеря DevEx. Publish, настройка dashboard, DevEx — только руками владельца.
- Без лутбоксов/рулетки/«ставок на реальные деньги» (436-ФЗ). Монетизация только: Game Pass + Developer Products + Premium Payouts.
- Синк только на получение (fetch + pull --ff-only). Push — только вручную и только в `-drm-ROBLOX-games`.
- Ветка `vibe/multi-project-sync-2fbc9b` (PR #11) **заморожена** — туда не пушить.
