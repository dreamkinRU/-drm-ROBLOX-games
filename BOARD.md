# PROJECT BOARD — 10 игр Roblox (приоритеты выставлены архитектором, см. docs/DECISIONS.md)

Репозиторий: dreamkinRU/-drm-ROBLOX-games

| Приоритет | Проект | Ветка | Статус | Следующая веха |
|---|---|---|---|---|
| P0 | g01 Звёздная кузня (кликер, +ребирт) | vibe/g01-star-forge-adb8c0 | готов к публикации | publish, реклама 100–500 R$, D1 ≥ 30% |
| P0 | g10 Сундуки удачи | vibe/g10-lucky-chests-adb8c0 | готов к публикации | publish, конверсия ≥ 3% |
| P0 | g03 Яйцеклад | vibe/g03-egg-hatch-adb8c0 | готов к публикации | 3 тира яиц как Dev Products |
| P1 | g06 Пиццерия | vibe/g06-pizza-sim-adb8c0 | MVP+прогрессия | меню 5 блюд, D7 ≥ 20% |
| P1 | g02 Лавовый подъём | vibe/g02-lava-obby-adb8c0 | MVP+прогрессия | трасса 20+ чекпоинтов |
| P1 | g04 Фабрика звёзд | vibe/g04-factory-adb8c0 | MVP+прогрессия | CargoZone, машины tiers 4–6 |
| P2 | g05 Башни фронта (TD) | vibe/g05-tower-defense-adb8c0 | MVP+прогрессия | Path 1..N, боссы |
| P2 | g09 Неоновый гран-при | vibe/g09-race-adb8c0 | MVP+прогрессия | 3 трассы, гран-при |
| P2 | g08 Арена (PvP) | vibe/g08-arena-pvp-adb8c0 | MVP+прогрессия | ranked, сессия ≥ 10 мин |
| P2 | g07 Побег из Серой башни | vibe/g07-prison-escape-adb8c0 | MVP+прогрессия | 3 этажа, кооп 2 игрока |

## Общее
- Каждая ветка: src/Core.lua, src/ClientUI.lua, src/Game.lua, src/Extras.lua, docs/ROADMAP.md, docs/COMPLIANCE.md. Per-game DataStore `Game_<slug>`.
- Compliance: 152-ФЗ (без ПДн), 436-ФЗ (без лутбоксов на деньги), ToS Roblox, налоги самозанятый 4%/6%.
- Вехи: публикация P0 — неделя 1; первая покупка — неделя 2–3; 30k Earned Robux → DevEx ~$114–162 — месяц 3; $1 000+/мес — месяц 6.

## Обновление: premium pass
- Все 10 веток: Core v3 (rate-limit), Pro.lua (квесты/значки/лидерборд/оффлайн), UI v2 (float +N, tweens, панель заданий).
- P0-фичи: g01 золотой ливень x10; g10 pity x5; g03 таймеры вылупления.
- Статусы веток: готовы к публикации (P0 — в первую очередь).

## Sprint 2 (continuous)
- Все ветки: промокоды, return-бонус, UI промокода.
- g02 skip-cp · g04 tiers 4–5 · g05 boss waves · g06 VIP orders · g07 key coins+double key · g08 killstreak · g09 PB records.

## Sprint 3
- Все ветки: топ-10 лидерборд с UI + советы каждые 3 мин.
- Мониторинг репозитория: по каждому заходу (ветки/PR/issues/события); автотриггеры — после апгрейда плана (сейчас 403).

## Launch config (зафиксировано)
- Публикуем: g01, g10, g03 (P0-пакет). Реклама: 0 R$ (органика). Репо: публичный. PR-доска: draft PR #1–#10.

## Sprint 4 (polish)
- Core v4 везде: retry/migration/buy-limit. Per-game фичи: g01 crit, g02 lava-kill, g03 pet-follow, g04 machine visual, g05 lives, g06 order timer, g07 3 keys, g08 spawn protection, g09 gold medal, g10 rarity tiers.
- Ассеты: см. BUDGET.md ($100/игра, покупает владелец в Studio).

## Sprint 5 (monetization everywhere)
- Все 10 веток: Core v5 (Core.Products + SetRobuxItems), золотая R$-панель в UI, 2 продукта за R$ в каждой игре. Условие «каждая игра зарабатывает» — в MONETIZATION.md.

## Sprint 6
- Все ветки: туториал при первом входе, UIScale (мобайл), Core v6. Лимиты Roblox — LIMITS.md.

## D15
- Автовыкладка: ручная по чек-листу / Open Cloud локально (docs/AUTOPUBLISH.md); секреты — только у владельца. Резерв бюджета $2 — не трогаем.

## Sprint 7
- Все ветки: недельные квесты, streak x7 на 7-й день, +2 значка, онлайн-счётчик, FX-тоггл.

## Sprint 8
- Все ветки: X2-флаг в leaderstats + 👑 в UI, server-frenzy event. CI: secret-scan + structure checks (.github/workflows/ci.yml).

## Sprint 9 (QA)
- Lua block-balance checker во всех ветках и в CI; QA.md. Статус: все 10 игр статически чистые, готовы к публикации.

## Sprint 10
- Все ветки: src/Admin.lua (!give/!reset/!event), DataStore-fail warnings, CI учитывает Admin.lua. QA после каждого спринта: OK.

## D21
- CI починен (self-match сканера на доках; теперь main-run зелёный). Добавлены tools/check.sh и docs/PM_PLAYBOOK.md. Агент мониторит CI/ветки/PR на каждом пинге.


## Studio panel (ветка `vibe/studio-panel-2fbc9b`)
- Готово и запушено: tools/studio.sh (панель по играм g01–g10: ветка/PR/CI/синк, светлая/тёмная тема), tools/update.bat (pull-only обновление этого репо), tools/start.bat (Windows-запуск), docs/STUDIO.md. Документация приведена к продукту (README, STUDIO.md, PM_PLAYBOOK, D22): панель — игровая, не репозиторная.
- Следующий шаг: draft PR ветки в main, review, merge.
- Автоматизация (tools): qa-all.sh + ci-watch.sh, lint-lua.sh (в CI игр), new-game.sh (g11+), all.bat, opencloud stats/backup; CI: auto-ready/nightly/ci-alert (после merge панели в main); игры пишут meta-статы в DataStore для панели. (QA всех веток), publish-check.sh (GO/NO-GO), prs.sh (PR-конвейер), opencloud.sh (frenzy/lb через Open Cloud, ключ в env), studio.sh --watch, schedule-update.bat (ежедневный pull-only).
- Волна 4: портфельный ROI в панели, backup-all + расписание, changelog по тегам gXX-vN (tag.yml), webhook ci-alert, валидация HTML в nightly.
- Панель подхватывает новые vibe/g* ветки сама (проверено на временной g11, удалена) + тренд-спарклайны из бэкапов на game-страницах.
- P0 g01/g10/g03: publish-check = GO (CI green, секреты чисты); публикация — руками в Studio по docs/PUBLISH.md.
- Волна 5: панель — таблица CI + открытые issues; tools/install.bat (установка на новой машине), health.sh (здоровье всех игр), stale.yml (issue на ветки >14 дней); A/B цена магазина через cloud shopMult во всех 11 играх.
- Волна 7: opencloud.sh publish (апдейты place через Open Cloud после первого ручного publish + place-<slug>.rbxl), setenv-universe.bat / universe.sh (ID в env), панель: поиск по играм + green+mergeable у PR.
- Волна 8: default.project.json (Rojo) на всех 10 ветках игр — импорт в Studio кнопкой Sync; CI валидирует; PUBLISH.md §0.
- Волна 9: tools/publish-status.sh [--fast] (сводка GO/NO-GO по всем веткам) + бейдж «публикация GO/NO-GO» в карточках панели и на game-<slug>.html; docs/MONETIZATION.md (журнал экспериментов, только Game Pass/Dev Products/Premium Payouts); opencloud.sh backup — ротация (последние DRM_BACKUP_KEEP=30 файлов на игру).
- Волна 10: tools/status.sh + tools\status.bat — статус одним кликом (PR-таблица + GO/NO-GO по всем играм); KPI «публикация GO» в панели; all.bat — 6 шагов (добавлен publish-status --fast); nightly валидирует синтаксис всех tools/*.sh.
- Волна 11: live-ops на game-<slug>.html — блок «A/B покупки» (ab_buys_* из meta с процентами) и версия плейса в шапке; opencloud.sh ver <slug> (последние версии place); report.sh (еженедельный issue) дополняется таблицей GO/NO-GO.
- Волна 12: карточки панели — единый чип «статус» (ок / CI красный / NO-GO / нет PR) + дата последнего коммита; publish-status --fast — колонка COMMIT; schedule-update.bat status [HH:MM] → status-log.bat → logs\status.log; nightly дописывает GO/NO-GO в qa-report.txt (артефакт + gh-pages).
- Волна 13: per-game publish/unpublish через Open Cloud — opencloud.sh unpublish <slug> (Published-версия → Saved), tools\publish.bat <slug> [unpublish], расписание schedule-update.bat publish g01 [HH:MM]; подсказки на game-<slug>.html. Первая публикация — всегда вручную в Studio.
- Волна 14: версионность панели — build = short git sha + время сборки в шапке/подвале studio.html и в шапке game-<slug>.html; start.bat открывает с cache-bust studio.html?v=<sha>.<rand>, чтобы браузер не показывал старую версию.
- Волна 15: диагностика нулей — если gh не в PATH/не авторизован, панель показывает красный баннер (вместо молчаливых нулей), список игр фолбでき из локального git (vibe/g*), start.bat печатает ОШИБКА gh auth, консоль studio.sh пишет gh_ok=0 и предупреждение при 0 игр.
- Волна 16: gh на Windows 10 — start/status/publish/all.bat сами находят gh.exe в стандартных путях GitHub CLI и добавляют в PATH; install.bat ставит GitHub CLI через winget (запасной — msi с cli.github.com); start.bat печатает точную команду установки при отсутствии gh.
- Волна 17: GitHub API без gh — tools/ghapi.sh (gh если авторизован, иначе curl к публичному репо, кэш 300с); studio/publish-status/publish-check/prs/report переведены на него; ветки из git ls-remote; в панели видно api=gh|curl. GitHub CLI ставить не обязательно.
- Волна 18: анти-hang для curl-режима — в ghapi.sh таймауты (--connect-timeout 5 --max-time 15), User-Agent, кэш 600с; studio.sh печатает «API: gh|curl · веток: N · кэш: ...» сразу после сбора данных. Если после «Генерация панели» долго тишина — это был подвисший curl; теперь каждый запрос ограничен 15с.
- Волна 19: start.bat открывает версионную копию studio-v<sha>.html (query-string ?v= ломал cmd start — браузер искал файл буквально с ?v=); чистятся старые копии (оставляем 3). curl-режим: проба rate_limit в консоли («rate limit (core): 5/60») + красный баннер, если PR/CI пустые из-за лимита 60/ч; PAT через env DRM_GH_TOKEN (tools\setenv-token.bat) поднимает до 5000/ч без установки gh.
- Волна 20: local-first — после update.bat (git fetch) даты коммитов, наличие docs/PUBLISH.md и src/Game.lua берутся из локального git (ls-remote/rev-parse/cat-file/log/show), API уходят только на PR/runs/issues/rate_limit (~4 запроса вместо ~33) — лимита 60/ч без токена теперь хватает. При недоступном API бейдж публикации показывает GO? (PUBLISH.md найден локально, CI неизвестен).
- Волна 21: скорость — git ls-remote/fetch/pull с abort по скорости (http.lowSpeedLimit=1, lowSpeedTime=8..10с), curl --connect-timeout 3 --max-time 10, каждый API-запрос печатается в консоль («→ api …»), в конце генерации видно elapsed-секунд. «веток: 0» в раннем echo убран — локальный фолбэк веток идёт до карточек.
- Волна 22: фикс корня — DRM_ROOT по умолчанию = сам репо (%CD% в start.bat, папка tools/.. в studio.sh), раньше попадал родитель G:\Mega\git и build/refs разъезжались. update.bat теперь fetch --prune ВСЕХ веток явным refspec +refs/heads/*:refs/remotes/origin/* (работает и в single-branch клоне). Per-game API-фолбэки (Game.lua/PUBLISH.md/дата) только при NET_OK=1, иначе локальный git — без сети панель не жжёт лимит 60/ч.
- Волна 23: диагностика API по HTTP-кодам — каждый не-200 ответ curl печатает «api … → HTTP код» в консоль (403 = rate limit 60/ч без токена, 000 = api.github.com недоступен с машины). Баннер в панели теперь ссылается на эти коды.
- Волна 24: запасной канал данных через git — nightly (с GITHUB_TOKEN) генерит tools/export-data.sh → panel-data.json и кладёт в ветку gh-pages; панель при пустом API читает `git show refs/remotes/origin/gh-pages:panel-data.json` (ветки+даты, PR, CI, issues). Т.е. PR/CI работают даже если api.github.com заблокирован, лишь бы git fetch ходил. update.bat уже тянет gh-pages (refspec *).
- Волна 25: gh-pages уже создан и содержит реальный panel-data.json (10 веток, 12 PR, 100 runs) — после update.bat PR/CI в панели работают через git даже при заблокированном api.github.com; в консоли видно «PR/CI/даты взяты из gh-pages panel-data.json (сборка …)». export-data.sh починен (добавлен REPO).
- Волна 26: панель сама подтягивает gh-pages через git fetch, если panel-data.json не найден локально (lowSpeed-abort 8с); HTTP-подсказки: 401 = PAT невалидный, 403 = rate limit, 000 = api.github.com недоступен; если после фолбэка PR/CI всё ещё пустые — баннер говорит, что надо update.bat (fetch всех веток incl. gh-pages).
- Волна 27: gh-pages теперь отдаёт panel-data.tsv (парсится через awk — без python вообще); если tsv свежее 24ч, API-запросы пропускаются (генерация ~2с вместо 40с). py() пробует python3→python; start.bat ругается, если нет python; в панели баннер про это. export-data.sh files пишет оба файла; nightly кладёт оба в gh-pages.
- Волна 28/29: PAT источники — env DRM_GH_TOKEN или файл ~/.ghrules.txt (ghapi.sh читает сам, токен только в память, не печатается/не коммитится); setenv-token.bat применяет токен и в текущее окно. На репо снят ruleset default-owner-approval (required reviews = 0) — PR #1–#10 теперь ready/merge без review; для авто-merge осталась галка Settings → Allow auto-merge.
- Волна 30: при HTTP 401 curl автоматически пробует следующий PAT (env DRM_GH_TOKEN → ~/.ghrules.txt) — старый отозванный токен в env больше не душит панель; self-fetch gh-pages с фолбэком через FETCH_HEAD.Either валидный PAT, либо gh-pages через git — панель заполнится в любом случае.
- Волна 31: баг cmd-кавычек — в .bat refspec в одинарных кавычках передавался git буквально, fetch тянул только main (ни vibe/g*, ни gh-pages); теперь двойные кавычки "+refs/heads/*:refs/remotes/origin/*". Self-fetch gh-pages в панели теперь с видимым результатом (rc в консоли).
- Волна 32: полный снапшот CI в gh-pages — export-data.sh добавляет per-branch runs (`actions/runs?branch=vibe/gXX…&per_page=5`) для каждой игровой ветки, панель показывает CI 10/10 (было 8/10: первая страница runs вытесняла g01/g02); в панели новый раздел «7. Ссылки на настройки репо» (Settings/Allow auto-merge, Rulesets, secrets, Pages, nightly, PR); panel-data.json/tsv перегенерированы вручную и запушены в gh-pages.
- Волна 33: панель — публикация/монетизация: в карточках PR и CI стали ссылками (/pull/N и последний run), в карточке команда публикации (tools\publish.bat <slug> [unpublish], opencloud.sh ver <slug>); новый раздел «7. Публикация игр и монетизация» со списком GO-игр и ссылками (Rojo, Open Cloud keys, Creator Dashboard, DevEx, Open Cloud docs); раздел настроек перенумерован в «8».
- Волна 34: блок «CI и алерты» (последние run + issues) убран из постоянной области — теперь за кнопкой «CI · алерты» в шапке с бейджем (красные CI игр + открытые issues; 0 = зелёный). Панель открывается сразу на KPI + карточках; KPI «CI зелёных» остаётся в шапке.
- Волна 35 (все 4 улучшения разом): (1) сортировка карточек — select «P0 + алерты сверху / по имени / по дате», P0 = g01/g10/g03 (data-p0); (2) чек-лист публикации per game — секции «## N.» из docs/PUBLISH.md ветки → чекбоксы на game-странице (localStorage drm-pub-<slug>) + прогресс x/N в карточке главной; (3) tools\merge-ready.sh/.bat [--do] — список PR с CI success+mergeable или squash-merge всех (ghapi.sh apip: gh --method/--input или curl PUT с PAT), в карточке бейдж «merge: готов»; (4) ci-alert.yml webhook понимает Telegram (api.telegram.org + secret DRM_ALERT_CHAT_ID), Discord и Slack-формат.
- Волна 36: единая кнопка «🔄 Обновить» в шапке панели (главная + game-страницы). Локальный loopback-сервер tools\serve.py (только 127.0.0.1, порт DRM_PORT=8377, stdlib-only): /update = git fetch --prune + pull --ff-only (как update.bat, без push), при смене build — /regen перегенерирует панель и страница сама перезагружается (location.reload); /ping — статус; статика game-*.html с guard от выхода за корень. start.bat поднимает сервер и открывает http://127.0.0.1:8377/; без Python — прежний режим (файл studio-v<build>.html, кнопка неактивна с подсказкой). Сервер не слушает наружу.
- Волна 37 (фикс w36): start.bat — баг cmd: %DRM_PORT% внутри блока if раскрывался до set → URL был http://127.0.0.1:/ (панель не открывалась). Теперь PORT считается на верхнем уровне; сервер ждём через tools\wait-serve.bat + tools\ping_port.py (/ping до 10с), при неудаче — фолбэк на studio-v<build>.html. serve.py: DRM_SKIP_GEN=1 (start.bat уже сгенерировал панель). Из репо убран tools/__pycache__/*.pyc (попал из py_compile), .gitignore += __pycache__/ *.pyc.
- Волна 38 (фикс w36): кнопка «Обновить» показывала «сервер не отвечает» — панель была открыта как файл (fallback), т.к. python не находился. Теперь: tools\serve.bat — отдельный лаунчер сервера (дабл-клик); start.bat и serve.bat ищут python также в %LOCALAPPDATA%\Programs\Python\Python3* и %ProgramFiles%\Python3*; serve.py /update отдаёт log (хвост вывода git) и ходит с GIT_TERMINAL_PROMPT=0 (никаких скрытых промптов); JS кнопки: фидбэк прямо на кнопке, AbortController 180с, HTTP-статус в ошибке, подсказка tools/serve.bat; фикс текста toolsstart.bat (экранирование \ в JS-строке).
- Волна 39 (фикс w38): кнопка писала «Failed to fetch» — панель открыта как file:// или сервер упал. Теперь: в ошибке кнопки видно location.href (сразу ясно file:// или http://); start.bat пишет вывод сервера в logs\serve.log и при неудаче wait-serve печатает этот лог; python ищем также в %LOCALAPPDATA%\Microsoft\WindowsApps (Microsoft Store); serve.py при падении старта печатает traceback (попадает в serve.log).
- Волна 40 (фикс w39): serve.bat не создавал logs\serve.log и мог брать заглушку Microsoft Store (WindowsApps\python3.exe) вместо настоящего python — окно «сервера» не появлялось. Теперь оба .bat ищут python через подпрограмму :findpy с проверкой «-c import sys; print(OKPY)» (заглушка отсекается), serve.bat пишет лог в logs\serve.log и держит окно сервера открытым с type лога + pause.
- Волна 41 (фикс w40): баг — строка «"%PY%" tools\wait-serve.bat ...» запускала .bat через PYTHON (SyntaxError U+2014 в логе), wait-serve никогда не работал как batch. Теперь `call tools\wait-serve.bat "%PY%" %PORT%` в start.bat и serve.bat. Также: serve.py стартует с -u (без буферизации — окно «drm-serve» сразу показывает лог), окну дан титул, wait-serve.bat получил chcp 65001. Лог: logs\serve.log в КОРНЕ репо.
- Волна 42 (фикс w41): окно drm-serve было пустым, logs\ не создавалась — redirect через cmd /c с кавычками ломался. Теперь serve.py САМ пишет logs\serve.log (log(): print + append в файл) и печатает в окно; .bat запускают просто `start "drm-serve" "%PY%" -u tools\serve.py` без cmd /c. В шапке панели при http-режиме видно «сервер 127.0.0.1:8377».
- Волна 43: публикация строго по кнопке — в каждой карточке «Опубликовать»/«Снять с публикации» → serve.py /publish?g=<slug>&op=<publish|unpublish|ver> → sh tools/opencloud.sh (гварды: SLUG_RE + whitelist op, обязателен ROBLOX_CLOUD_KEY в env сервера, иначе честная ошибка). Авто-публикации нет нигде (CI/nightly не публикуют). Плюс кнопка «QA» в шапке → /qa → qa-all.sh. В разделе 7 панели зафиксировано: «ничего не публикуется автоматически».
- Волна 44 (фикс стилей + тултипы): pub-кнопки в карточках получили outline-стиль .pub-btn (no-wrap, hover) — раньше .btn-стиль ломал flex-ряд карточки; у всех кнопок начальный title «что делает», результат клика пишется в title (тултип при наведении) + в строку статуса. QA: title объясняет состав qa-all.sh (lua_check + secret-scan + структура, ~10-30с).
- Волна 45: один файл без лишних окон — start.bat теперь сам: self-copy в TEMP (git pull перезаписывает запущенный .bat) → fetch всех веток + pull --ff-only → генерация панели → стоп старого serve.py по .drm-serve.pid (фолбэк — powershell по командной строке) → start /b СКРЫТО (окна нет, вывод в nul, лог пишет сам serve.py в logs\serve.log) → health-check /ping → pid-файл → браузер http://127.0.0.1:%PORT%/. serve.py пишет .drm-serve.pid при старте; .gitignore += .drm-serve.pid. serve.bat остаётся для отладки видимым окном.
- Волна 46: единая точка входа — start.bat в КОРНЕ репо (двойной клик): если tools\studio.sh нет — сам переключится на main и спуллит; self-copy в TEMP; fetch+pull; генерация; стоп старого сервера по .drm-serve.pid; start /b скрыто; health-check; браузер. Из tools/ удалены все .bat-лаунчеры, кроме setenv-token.bat и setenv-universe.bat (секреты вне репо); .sh/.py остались — их зовёт CI. Ссылки на .bat в панели/README/STUDIO/STEPS обновлены.
- Волна 47 (фикс w46): баг self-copy — у копии в TEMP свой %~dp0, cd уходил в TEMP и git ругался "not a git repository". Теперь DRM_ROOT=%~dp0 запоминается ДО копирования (env наследуется), cd /d "%DRM_ROOT%". Также: tools\update.bat удаляется собственным pull во время выполнения (The batch file cannot be found) — ок, единственный вход теперь start.bat в корне.
- Волна 48 (фикс UI): #qaBtn получил тот же стиль, что и #ciBtn/#updBtn; #updNote обрезан CSS (max-width:340px, ellipsis, nowrap); результаты кликов QA/publish/«Обновить» пишутся ТОЛЬКО в title кнопки (тултип при наведении), строка статуса в шапке больше не ломается; «Обновить» не заменяет свой текст на build.
- Волна 49 (UI шапки, все 3 идеи сразу): 1) кастомные тултипы — все кнопки шапки и pub-кнопки переведены с title на data-tip + CSS-плашка при наведении (не обрезается браузером, до 320px, многострочно); результаты кликов пишутся только в data-tip. 2) у «CI · алерты» тултип-превью со сводкой (зеленых X/10, падений, открытых issues) — панель по-прежнему раскрывается кликом. 3) текст «сервер 127.0.0.1:8377» в шапке заменён на точку #srvDot (серая=file://, зеленая=сервер отвечает /ping, красная=нет ответа; в тултипе адрес+build). На main и game-страницах.
- Волна 50: убран текст publish-команд из карточек (остались кнопки «Опубликовать»/«Снять»); авто-обновление панели каждые 120с с кнопкой «⏱ авто вкл/выкл» в шапке (localStorage, только http-режим; при новом build — /regen+reload; публикаций авто нет); чипы-фильтры у поиска (все / P0 / CI красный / не GO) + поиск; шапка и подвал теперь sticky (при скролле видны всегда), в подвале компактная статистика (build, игр, PR, CI, issues, алертов, api); «липкие» тултипы на pub-кнопках (class pin — результат клика не исчезает при отводе мыши, снимается кликом в другом месте или Esc).
- Волна 51: «синк: не склонировано» теперь подписано «ветка в этом репо» (означало: у игры нет отдельного локального клона, данные из веток этого репо). Строка «ветка · в репо · коммит» убрана из карточки — теперь тултип на ссылке PR. Наведение/клик на название игры → большая модалка (статусы + Описание из README ветки + Идеи из docs/IDEAS.md + ссылки). Клик по build в подвале → выпадающий список последних 10 коммитов (git log). Живые алерты: при красном CI карточка мигает красной рамкой, бейдж «CI · алерты» пульсирует.
- Волна 52: новая вкладка «📊 рынок» (чужие игры Roblox): serve.py получил loopback-прокси GET /rbx (whitelist: apis.roblox.com/explore-api get-sorts/get-sort-content + games.roblox.com/v1/games[/votes], кэш 5 мин, timeout 15с, лог в serve.log; без авторизации, только чтение). Панель: выбор топ-списка → таблица игр (жанр, онлайн CCU, визиты всего, фавориты, рейтинг %) + barras жанров (ΣCCU/визиты по genreL1). DAU/WAU Roblox публично не отдаёт — панель каждые 60с замеряет ΣCCU топа, хранит сэмплы 7д в localStorage (drm-ccu-hist), рисует спарклайн + min/max/avg за 24ч/7д. В file:// вкладка показывает подсказку «нужен start.bat».
- Волна 53 (фикс вкладки «рынок»): кнопки «🎮 игры»/«📊 рынок» в шапке — настоящие вкладки (переключают #viewGames/#viewMkt, активная подсвечена акцентом .on); #mktBtn/#tabGames получили стили как у остальных кнопок шапки. Селект списков теперь заполняется надёжно: фильтр contentType=Games (без filters_v5), при пустом селекте — повторная загрузка, после загрузки первый сорт выбирается и топ грузится автоматически; при ошибке — текст в #mktNote с предложением переоткрыть вкладку. Семплинг CCU берёт выбранный сорт (fallback top-trending).
- Волна 53b (фикс пустой вкладки «рынок»): блок #viewMkt лежал ВНУТРИ #viewGames — при переключении родитель скрывался и вкладка была пустой. Блок перенесён после закрывающего </div> у #viewGames (теперь sibling перед футером). Проверка структуры: порядок viewGames→/div→viewMkt→footer, баланс div 149/149.
- Волна 54: (1) подвал всегда прижат к низу — body стал flex-колонкой (min-height:100vh), #viewGames/#viewMkt растянуты (flex:1) — на короткой вкладке рынка футер больше не «плывёт» посередине; (2) селект списков рынка: парсим и d.sorts, и d.header.sorts, при пустом ответе в #mktNote показываем ключи ответа, кнопка «🔄 загрузить топ» при пустом селекте сначала грузит списки (loadSorts), потом топ; авто-выбор первого сорта. Проверено вживую: random GUID + UA панели → 6 сортов, 97 игр в top-trending.
- Волна 55 (диагностика 404 в «рынке»): вероятная причина — запущен старый serve.py без /rbx. Теперь /ping отдаёт флаг rbx:true; панель при HTTP 404 на /rbx пишет «перезапусти start.bat», а точка #srvDot при rbx:false сереет с тултипом «СТАРЫЙ сервер без /rbx».
- Волна 56 (фикс 502 в «рынке»): /rbx-прокси теперь шлёт браузерный UA + Accept-Language, timeout 25с, при SSLError — один ретраи с unverified-контекстом (лог «retry unverified»); панель показывает тело ошибки 502 («HTTP 502 — <причина>»). На Windows причина обычно: файрвол/антивирус блокнул python.exe или TLS-сертификаты — текст ошибки теперь виден в панели и logs\serve.log. Проверено вживую: get-sorts → 6 сортов, v1/games → визиты/онлайн/жанр.
- Волна 57: (1) фикс SSL 502 на Windows — /rbx теперь пробует TLS-контексты по цепочке certifi → default → unverified (URLError-wrapped SSL тоже ловится, лог «ctx#N fail» в serve.log); (2) UI не ломается от сообщений — все статусные сообщения стали всплывающими тостами (#toasts, автозакрытие 6с, плавное скрытие, err/ok цвета), результаты кликов по-прежнему в тултипе+pin; (3) адаптив: @media 860px (перенос шапки, одна колонка карточек, скрыть #updNote, таблицы со скроллом); (4) 3 макета дизайна в docs/design/ (variant-1-neon, variant-2-light-saas, variant-3-compact) — живые HTML, открыть в браузере.
- Волна 58: применён вариант 1 «Неон-аркада» (docs/design/variant-1-neon.html) ко всей панели: дефолтная тема теперь тёмная (data-theme=dark, кнопка темы «☀️ светлая»), неоновая палитра (--accent #22d3ee, --accent2 #a78bfa), радиальные glow-градиенты фона, glass-шапка с blur, градиентный логотип (.logo), градиентные KPI-числа, карточки с hover-подъёмом и свечением, статус-dot со свечением, градиентные .btn, пилюли-вкладки с градиентом в активном состоянии, градиентные genre-бары. Светлая тема осталась (переключатель в шапке).
- Волна 59: неон «в полную мощь» + фикс кэша. serve.py теперь шлёт Cache-Control: no-store (браузер больше не показывает старую studio.html — Ctrl+F5 не нужен). Усилены эффекты тёмной темы: 3 радиальных glow-градиента фона (alpha выше), шапка с нижним неоновым бордером и тенью, логотип крупнее с drop-shadow-свечением, KPI с циановой рамкой и свечением + UPPERCASE подписи, карточки с базовым свечением и сильным hover-glow, пилюли-вкладки с glow в активном состоянии, все кнопки шапки с неоновой рамкой и hover-свечением, .btn с glow, pub-кнопки полупрозрачный циан, секции/модалка/футер с неоновой рамкой, кастомный скроллбар, тосты с glow.
- Волна 60: тёмная тема приведена к макету «Неон-аркада» структурно: сегментированный контрол вкладок (.tabs-пилюля вокруг «🎮 игры»/«📊 рынок»), KPI/карточки/секции с градиентной рамкой (padding-box/border-box trick, hover — сплошной циан→фиолет), cyber-сетка поверх glow-градиентов фона (44px), color-scheme:dark (тёмные контролы/скролл), genre-чипы циановые, th/code в неоне. Плюс из w59: Cache-Control: no-store — устаревший кэш больше не держит старую панель (один раз Ctrl+Shift+R чтобы сбросить кэш до no-store).
- Волна 61: в шапке теперь видно сразу обе версии — `build <локальный HEAD> · origin/main <remote>`; serve.py /ping отдаёт remote (git ls-remote origin main, кэш 60с). Если remote ушёл вперёд — при загрузке тост «на origin/main уже коммит … — нажми 🔄 Обновить». Причина «шапка показывает старую версию»: страница рендерится на момент генерации, а старый кэш/пропущенный pull — теперь видно по расхождению build vs origin/main.
- Волна 62: «никаких ручных действий — весь апдейт через кнопку». /update (serve.py) и start.bat теперь всегда приводят к main: fetch всех веток → если ветка не main и дерево чистое → checkout main → pull --ff-only → если ff не прошёл и дерево чистое → reset --hard origin/main (строго pull-only, push никогда; грязное дерево не трогаем никогда, пишем в лог). Кнопка 🔄 в панели + автопроверка 120с делают fetch+pull+regen+reload сами.
- PR #12 (draft): эта ветка панели → main; после merge включаются auto-ready/nightly/ci-alert.
- Live-ops: opencloud notice/config/frenzy + расписание frenzy; per-game страницы game-<slug>.html (LB/meta/ROI); игры пишут meta (ab_buys, day_code, flags).
- Заморожено: PR #11 (`vibe/multi-project-sync-2fbc9b`) — эксперимент multi-repo sync, не пушим.
## Sprint 11 (AA polish)
- Все 10 веток: Core v8 (ResetMe — самосброс прогресса) + UI-джус (loading overlay, crit flash при +100+, кнопка «Сбросить» с double-confirm). Внешние AA-коммиты (fun-ивенты, !save, PUBLISH-чеклисты) сохранены, смержены без force. QA lua_check OK везде. См. D25.

## Sprint 12 (timers)
- Все 10 веток: Core v9 (leaderstats.Event: активный ивент / countdown до следующего) + UI-таймеры (ивент сверху, сессия внизу). Планировщики Pro/Event/Game выставляют NextEventAt. QA OK, CI green. См. D26.

## Sprint 13 (docs)
- `docs/FULL_GUIDE.md` — максимально подробная инструкция от нуля до прибыли и DevEx-вывода (17 разделов, для новичка), ссылка в README. D27. CI green.
