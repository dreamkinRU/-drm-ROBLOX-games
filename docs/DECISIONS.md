# Decision Log (ADR) — архитектор Vibe

## D1 — Порядок публикации (приоритеты)
P0: g01 кликер, g10 сундуки, g03 яйца — быстрый цикл, высокий D1, простая монетизация.
P1: g06 пиццерия, g02 обби, g04 тайкун.
P2: g05 TD, g09 гонки, g08 PvP, g07 escape — сложнее в контенте, позже.
Обоснование: сначала то, что выходит на 30k Earned Robux быстрее всего.

## D2 — Монетизация (единая для всех 10)
- 1 Game Pass «x2» = 199 R$ (permanent) + 2–3 Developer Products на игру.
- Цены: «удобные» 50–150 R$, якорный 1000+ R$. Без лутбоксов на реальные деньги (436-ФЗ).
- Premium Payouts — пассивно, ничего кодить не надо.

## D3 — Удержание
- В каждой игре: Extras.lua (ежедневные награды со streak + бонусы за 5/30/60 мин).
- Обновление каждую неделю в пятницу; аналитика — только встроенная Creator Hub (без внешних HTTP-вызовов).

## D4 — Данные
- Per-game DataStore: `Game_<slug>` (Core.StoreName задаётся в Game.lua). Раньше был общий — исправлено.
- Вся экономика на сервере; клиент шлёт только события (Action/Buy/Hit).

## D5 — Compliance
- 152-ФЗ: без сбора ПДн. ToS Roblox: без читов/продажи Robux вне платформы.
- Налоги РФ: самозанятый 4%/6%; DevEx-доход декларируется.

## D6 — Первый релиз фичи
- g01 получил rebirth (id=4 в магазине, цена 10k*(n+1), бонус +50% за ребирт навсегда) — шаблон для остальных кликер/sim-игр.

## D7 — DevEx цель
- 30 000+ Earned Robux → Cash Out (~$114 по $0.0038; до $162 по $0.0054 для US 18+), раз в месяц, 13+ (до 18 — родитель), W-9/W-8.

## D8 — Premium pass (все 10 игр)
- Core v3: rate-limit 20 действий/сек (анти-эксплойт), счётчик Actions.
- Pro.lua (все игры): ежедневные квесты с наградами, значки (BadgeService, ID-заглушки), глобальный лидерборд (OrderedDataStore LB_<slug>), офлайн-доход (cap 2ч, x0.5 от Auto).
- ClientUI v2: плавающий «+N», твин-анимация кнопки, панель «Задания дня».
- Флагманские фичи P0: g01 — «золотой ливень» x10 (Event.lua); g10 — pity x5 каждый 10-й сундук; g03 — таймеры вылупления 2/10/30с.

## D9 — Continuous sprint (каждый заход — новый коммит)
- Общий слой v2 во всех 10: промокоды WELCOME/BOOST/STAR, бонус за возвращение (до 7 дней), UI-поле промокода.
- Фичи по веткам: g02 skip-чекпоинт (id=2), g04 машины tiers 4–5, g05 боссы каждую 5-ю волну, g06 VIP-заказ x5 каждый 3-й, g07 ключ=+25 монет + двойной ключ, g08 killstreak, g09 личный рекорд (PB).

## D10 — Sprint 3: social layer
- Глобальный топ-10 лидерборд (OrderedDataStore LB_<slug>, GetSortedAsync) с UI-панелью, обновление каждые 15с.
- Ротация серверных советов каждые 3 мин (мягкий retention).
- Мониторинг: события/PR/issues репозитория проверяются на каждом заходе; постоянные вебхук-триггеры недоступны на free-плане (403) — альтернатива: каждый пинг = цикл monitor+dispatch.

## D11 — Launch config (зафиксировано выбором пользователя)
- Первая публикация: P0-пакетом — g01 + g10 + g03 одновременно.
- Реклама: 0 R$ — только органика на старте; бюджет включаем после первых метрик D1.
- Репозиторий остаётся публичным.
- Доска ревью: 10 draft PR (#1–#10), по одному на ветку игры, base = main.

## D12 — Sprint 4 (polish) + бюджет ассетов
- Core v4: DataStore retry x3, миграция сохранений (Version=1), rate-limit покупок 10/с.
- Per-game: g01 криты x5 (10%), g02 лава убивает (Part "Lava"), g03 питомец следует, g04 визуал машины при покупке, g05 жизни базы (20, 0 = обнуление монет), g06 заказы сгорают за 30с, g07 до 3 ключей на карте, g08 защита 3с после респавна, g09 золотая медаль <60с x2, g10 тиры редкости сундуков.
- Бюджет: $100/игра на ассеты — список в BUDGET.md; покупки совершает владелец аккаунта в Studio (я покупки не совершаю).

## D13 — Условие «каждая игра приносит доход» (зафиксировано)
- Во всех 10 ветках: 2 Dev Products за R$ (99/299 R$) + Game Pass x2 199 R$ + Premium Payouts (авто). См. MONETIZATION.md.
- Валюты: R$ → DevEx → $ → банк → ₽. Внутриигровые монеты не выводятся напрямую.

## D14 — Sprint 6 (UX + лимиты)
- Онбординг-туториал при первом входе (оверлей, DoneTutorial, TutorialDone в leaderstats) + UIScale под мобильные экраны — во всех 10 ветках.
- Лимиты Roblox и как их соблюдаем — в LIMITS.md.

## D15 — Автовыкладка и резерв бюджета
- Автопубликация в аккаунт: только вручную по чек-листу или через Open Cloud локально у владельца (docs/AUTOPUBLISH.md). Секреты (cookie/API key) я не принимаю никогда.
- Резерв: $2 из любого бюджета неприкосновенны (BUDGET.md).

## D16 — Sprint 7 (retention max)
- Недельные квесты (1000 действий +5000, 60 мин +3000, 100k монет +20000) с недельным сбросом; 7-й день streak = x7 к ежедневной награде; значки Rich100k и Veteran60; UI: счётчик онлайна, переключатель FX. Во всех 10 ветках.
- Режим работы: спринты по каждому пингу; лимиты Roblox не расходуются (LIMITS.md).

## D17 — Уточнение бюджета
- $100/игра = бюджет на разработку (ассеты/фриланс/инструменты), не in-game покупки. Оплата — только владельцем аккаунта; резерв $2 неприкосновенен.

## D18 — Sprint 8 (CI + social flair)
- CI workflow (.github/workflows/ci.yml): скан секретов (токены/приватные ключи/ROBLO-cookie паттерны) + проверка структуры веток; падает на push/PR.
- VIP-корона 👑 в счётчике при наличии Game Pass x2; глобальное событие «лихорадка сервера» (+100 каждые 10с, 60с, каждые ~8–15 мин) — во всех 10 ветках.

## D19 — Sprint 9 (QA)
- tools/lua_check.py (баланс блоков Lua) во всех ветках + в CI; QA.md — отчёт готовности. Локальный прогон: все 10 веток OK.
- Единственный ручной шаг: Play Solo + ID pass/products + Publish (нужен доступ к Studio владельца).

## D20 — Sprint 10 (admin tooling)
- src/Admin.lua во всех 10 ветках: чат-команды владельца (!give N, !reset, !event — ручной запуск лихорадки). ADMINS-таблица для доп. админов.
- Core: warn() при фейле DataStore после 3 ретраев. CI: проверка src/Admin.lua в структуре.

## D21 — CI fix + PM playbook
- Root cause падений CI: secret-scan сам находил слово ROBLOSECURITY в docs/AUTOPUBLISH.md (док легитимно его упоминает). Фикс: скан только по коду (*.lua/*.py/*.yml). После фикса run на main = success (run 46325934625).
- Добавлены tools/check.sh (2-минутный дашборд владельца) и docs/PM_PLAYBOOK.md. CI развёрнут на все игровые ветки.

## D22 — Скоуп продукта: Roblox-панель, а не GitHub-менеджер
- Продукт = 10 Roblox-игр (ветки `vibe/gXX-...-adb8c0`, PR #1–#10) + панель управления играми на ветке `vibe/studio-panel-2fbc9b`: tools/studio.sh → studio.html (карточки по играм: ветка/PR/CI/синк, светлая/тёмная тема), Windows-лаунчеры tools/update.bat (pull-only) и tools/start.bat, runbook docs/STUDIO.md.
- Панель игровая, не репозиторная: «проекты» в ней — это игры g01–g10 (ветки этого репо). Метрики D1/D7/конверсия — прочерки до ручного ввода в Creator Hub.
- Эксперимент «мониторинг/синк множества внешних репо в DRM_ROOT» живёт только в PR #11 (ветка `vibe/multi-project-sync-2fbc9b`) — заморожен, в продукт и документацию не входит. update.bat обновляет только этот репо (fetch + pull --ff-only, без обхода соседних папок).
- Документация приведена к продукту: README (студия + панель), docs/STUDIO.md, docs/PM_PLAYBOOK.md, BOARD.md.
## D25 — Sprint 11 (AA polish) + интеграция внешних коммитов
- На игровых ветках появились внешние AA-коммиты (тематический fun-ивент в каждой игре, admin !save, PUBLISH-чеклист, crit-апгрейд #5 в g01, METEOR в g01). Sprint-11 (loading screen, crit flash, self-reset через ResetMe) вмержен поверх них: rebase для g01, fast-forward + новый коммит для g02–g10. Без force-push, чужие коммиты сохранены, конфликтов не было (разные файлы).
- Core v8: RemoteEvent ResetMe — игрок сам сбрасывает прогресс (Data=Defaults, Sync, Notify). ClientUI: оверлей «Загрузка» до готовности leaderstats+ActionLabel, flash-экран при приросте ≥100 монет, кнопка «Сбросить» с двойным подтверждением (окно 5с).
- QA: tools/lua_check.py OK на всех 10 ветках (g01: 7 файлов, g02–g10: по 6). CI после пушей — green.

## D26 — Sprint 12 (таймеры для запусков ивентов)
- Core v9: в leaderstats добавлен StringValue `Event`; 1-секундный цикл Core для каждого игрока сканирует `d.Extra` на таймстампы (>1e9) — активный ивент пишется как `A|Имя|осталось_сек`, иначе countdown до `Core.NextEventAt` как `N|сек`, иначе пусто.
- Планировщики ивентов (Pro.lua frenzy 480–900с, g01 Event.lua золотой ливень 60–120с, fun-ивенты в Game.lua 240–420с) теперь выставляют `Core.NextEventAt/NextEventName` при запуске.
- ClientUI: лейбл таймера ивента сверху (активный «⚡ Имя — Nс» / «Следующий ивент через m:ss») + таймер сессии внизу слева. Все 10 веток, QA lua_check OK, CI green, пуши fast-forward без force.

## D27 — Полное руководство для владельца (docs/FULL_GUIDE.md)
- Создан `docs/FULL_GUIDE.md` (17 разделов): регистрация аккаунта + 2FA + безопасность (никогда не давать cookie/API-ключи), установка клиента и Studio, структура репозитория и веток, пошаговая сборка игры в Studio (куда вставлять Core/ClientUI/Game/Extras/Pro/Admin/Event), Play Solo QA, публикация (Public, 0 R$, Playable), монетизация (Game Pass 199 R$ → `Core.PassId`, Dev Products 99/299 R$ → ID в `Game.lua`, Premium Payouts авто), иконки/превью, реклама (Sponsored 100–500 R$/день + органика), ежедневный мониторинг (Analytics/Finances + GitHub Actions + `tools/check.sh`), DevEx-вывод (30 000 Earned Robux, 13+/родитель, W-8BEN, $0.0038/R, Cash Out раз в месяц → USD → банк → ₽, самозанятый 4%/6%), комплаенс (ToS, 436-ФЗ, 152-ФЗ), автопубликация только безопасными путями (AUTOPUBLISH.md), FAQ, глоссарий, план на 6 месяцев. Ссылка добавлена в README.md.

## D28 — Волна 9 (публикация + деньги)
- `tools/publish-status.sh [--fast]`: таблица GO/NO-GO по всем `vibe/g*` — полный `publish-check.sh` на ветку либо `--fast` только по GitHub API (CI head + наличие `docs/PUBLISH.md` + PR). Панель: бейдж «публикация GO/NO-GO» в каждой карточке и на `game-<slug>.html`; сам publish — всегда ручной в Studio (Rojo Sync → `docs/PUBLISH.md`).
- `docs/MONETIZATION.md`: законные рычаги (только Game Pass + Developer Products + Premium Payouts, без лутбоксов по 436-ФЗ); уже в коде всех игр: A/B цена `shopMult`, frenzy (`frenzyMult` + расписание), `notice`, промо `day_code`, счётчики `ab_buys_*`/`flags` в meta. Деньги вводятся в панели (`drm-money-<slug>`, KPI ROI портфеля); журнал экспериментов — таблица дата/игра/эксперимент/метрика/результат/решение.
- `opencloud.sh backup`: ротация — хранятся последние `DRM_BACKUP_KEEP` (по умолчанию 30) JSON-бэкапов на игру; по ним — спарклайны трендов на странице игры.

## D29 — Волна 10 (статус одним кликом)
- `tools/status.sh` + `tools\status.bat`: одна команда = PR-таблица (`prs.sh`) + GO/NO-GO по всем играм (`publish-status.sh --fast`); только чтение через gh, без pull/push (обновление — `update.bat` отдельно).
- Панель: KPI «публикация GO» (n_go/n_games) рядом с CI; в инструкциях — status.bat.
- `tools\all.bat`: 6 шагов — update → qa-all → prs → publish-check (текущая ветка) → publish-status --fast (все игры) → панель watch.
- `nightly.yml`: шаг «синтаксис всех shell-скриптов» (`sh -n tools/*.sh`) — регрессия panel-скриптов ловится ночью.

## D30 — Волна 11 (live-ops на странице игры)
- `opencloud.sh ver <slug>`: последние версии плейса (name/versionType/createTime) через cloud v2, place id из `ROBLOX_PLACE_MAP`.
- `game-<slug>.html` (при `ROBLOX_CLOUD_KEY`): блок «A/B покупки» — `ab_buys_*` из meta с долями в %, и версия плейса в шапке страницы. A/B-эксперименты фиксируются в `docs/MONETIZATION.md`.
- `tools/report.sh` (еженедельный issue через weekly.yml) дополняется таблицей GO/NO-GO (`publish-status.sh --fast`).

## D31 — Волна 12 (здоровье карточек + снимки статуса)
- Панель: чип «статус» в каждой карточке (ок = CI success + публикация GO; CI красный / NO-GO / нет PR — предупреждения) + дата последнего коммита ветки (branches API).
- `publish-status.sh --fast`: колонка COMMIT (дата head-коммита ветки).
- `tools\schedule-update.bat status [HH:MM]` → `tools\status-log.bat` → ежедневный снимок `sh tools/status.sh` в `logs\status.log`.
- `nightly.yml`: GO/NO-GO (`publish-status.sh --fast`) дописывается в `qa-report.txt` (артефакт panel-status + gh-pages).

## D32 — Волна 13 (per-game publish / unpublish)
- `opencloud.sh publish <slug>` — per-game апдейт place (было); добавлен `unpublish <slug>`: находит Published-версию плейса и PATCH → `versionType: Saved` (игра уходит в приват). Ключ со scope place publish, place id из `ROBLOX_PLACE_MAP`, файл `place-<slug>.rbxl` в корне ветки для publish.
- Windows: `tools\publish.bat <slug> [unpublish]`; расписание: `schedule-update.bat publish g01 [HH:MM]` → ежедневный publish.bat.
- Первая публикация — всегда ручная в Studio (ToS); unpublish — легален через Open Cloud. Подсказки добавлены на `game-<slug>.html`.

## D33 — Волна 14 (версионность панели)
- `studio.sh`: `build <short sha>` + `STAMP` (время генерации) — в шапке и подвале `studio.html`, в шапке `game-<slug>.html`. Сравниваешь с `git rev-parse --short HEAD` после `update.bat`.
- `start.bat`: открывает `studio.html?v=<sha>.%RANDOM%` (cache-bust на каждый запуск), build вычисляет из git. Если build не сменился — страница старая, Ctrl+F5.

## D34 — Волна 15 (диагностика нулевых счётчиков)
- Причина «нули при свежем build»: данные PR/CI идут из GitHub API через gh; build — из локального git. Без авторизации в gh, gh api молча пустой.
- studio.sh: проверка gh auth → при фейле красный баннер в шапке панели; список веток фолбэк из локального git (`for-each-ref origin/vibe/g*`); консоль печатает `gh_ok=0` и ВНИМАНИЕ при 0 игр.
- start.bat: проверка gh auth → печатает «ОШИБКА: gh не авторизован …» до открытия панели. Лечение: авторизуй gh в Git Bash и проверь `gh auth status`.

## D35 — Волна 16 (gh на Windows 10: автопоиск и установка)
- Причина «gh не найден»: GitHub CLI не установлен / не в PATH. start.bat/status.bat/publish.bat/all.bat теперь сами ищут `gh.exe` в `%ProgramFiles%\GitHub CLI`, `%LOCALAPPDATA%\Programs\GitHub CLI`, `%ProgramFiles(x86)%\GitHub CLI` и добавляют в PATH на время запуска.
- install.bat: если gh нет — `winget install --id GitHub.cli -e --accept-source-agreements --accept-package-agreements`; запасной вариант — msi с cli.github.com. После установки: НОВОЕ окно терминала → авторизация gh → `gh auth status`.
- start.bat при отсутствии gh печатает точную команду установки.
- На Windows 10 без winget: App Installer из Microsoft Store, либо msi напрямую.

## D36 — Волна 17 (GitHub API без обязательного gh)
- Новый `tools/ghapi.sh`: `GH_SRC=gh` (если gh авторизован) иначе `GH_SRC=curl` — публичный репо через api.github.com без токена (лимит 60 запросов/ч, кэш ответов 300с в `${DRM_CACHE:-$TMPDIR/drm-api-cache}`). Подключается в studio.sh, publish-status.sh, publish-check.sh, prs.sh, report.sh.
- studio.sh: ветки — `git ls-remote` (без API), далее фолбэк API, далее локальный git; все jq-вызовы переведены на apic+py (python3). В консоли и подвале: `api=gh|curl`.
- Без gh и curl — красный баннер; только локальный git — ветки из `for-each-ref`, PR/CI пустые.
- start.bat: предупреждения учитывают curl (встроен в Windows 10); gh нужен только для мутаций (`prs.sh --ready-green`) и снятия лимита 60/ч.
- `.gitignore`: studio.html, game-*.html, status.html, qa-report.txt, logs/, .drm-cache/.
- GitHub CLI ставить НЕ обязательно: `C:\Program Files\Git` + встроенный curl Windows 10 достаточно для панели.

## D37 — Волна 18 (curl не должен вешать панель)
- Symptom: start.bat → «Генерация панели…» и тишина — curl в ghapi.sh без таймаута ждал сеть (firewall/прокси) бесконечно.
- Fix: `curl -s --connect-timeout 5 --max-time 15 -H User-Agent -H Accept` в ghapi.sh; TTL кэша 300→600с; studio.sh печатает «API: $GH_SRC · веток: N · кэш: $DRM_CACHE» после сбора данных.
- gh по-прежнему опционален; без него панель работает на curl (публичный репо).

## D38 — Волна 19 (start.bat versioned file + лимит API в curl-режиме)
- Bug: `start "" "studio.html?v=<sha>.<rand>"` — cmd передаёт `?v=…` как часть имени файла, браузер не находит его. Fix: start.bat копирует `studio.html` → `studio-v%VER%.html` и открывает её; старые копии чистятся (оставляем 3); .gitignore += studio-v*.html.
- curl-режим без токена = 60 запросов/ч к api.github.com; при исчерпании PR/CI пустые. Fix: `ghapi.sh` поддерживает `root/*` пути и PAT в env `DRM_GH_TOKEN` (заголовок Authorization: Bearer → 5000/ч); `tools\setenv-token.bat` сохраняет PAT в user env (токен только в env, не в репо). studio.sh в curl-режиме печатает «rate limit (core): N/60» и красный баннер с подсказкой, если runs/PR пустые.
- gh по-прежнему не обязателен.

## D39 — Волна 20 (local-first: минимум запросов к GitHub API)
- Мотив: в curl-режиме без токена лимит 60 запросов/ч; панель делала ~33 вызова на генерацию → PR/CI/даты пустые при исчерпанном лимите.
- studio.sh/publish-status.sh: ветки — `git ls-remote` (фолбэк for-each-ref), sha ветки — ls-remote или `rev-parse refs/remotes/origin/...`, дата коммита — `git log -1 --format=%ci <sha>` локально, наличие docs/PUBLISH.md — `git cat-file -e`, src/Game.lua — `git show` локально; API (apic) — только фолбэк и для PR/runs/issues. Итого ~4 запроса на генерацию.
- pub badge: ci неизвестен + PUBLISH.md есть локально → «GO?» (янтарный); ci=success + PUBLISH.md → GO; failure/нет файла → NO-GO.
- prs.sh: CI берётся из одного запроса actions/runs (по всем веткам), а не per-PR check-runs.

## D40 — Волна 21 (быстрый запуск даже при плохой сети)
- Symptom: start.bat долго «висит» после «Генерация панели…» — git ls-remote и curl без жёстких лимитов ждали сеть бесконечно.
- Fix: `git -c http.lowSpeedLimit=1 -c http.lowSpeedTime=8` для ls-remote (и 10с для fetch/pull в update.bat); curl `--connect-timeout 3 --max-time 10`; в apic (curl-режим, cache miss) печатается `→ api <path>` в stderr; в конце studio.sh — elapsed секунд.
- Порядок вывода: ранний echo «веток: N» убран (фолбэк локальных веток идёт до карточек) — не пугаться нулю до генерации карточек.

## D41 — Волна 22 (правильный корень репо + fetch всех веток + нет лишних API-вызовов)
- Bug: DRM_ROOT по умолчанию был родитель (G:\Mega\git), из-за чего build в панели (git -C родителя) не совпадал с studio-v<sha>.html и локальные refs веток не находились → per-game запросы уходили в API (30 вызовов, лимит 60/ч съедался, 42с).
- Fix: start.bat — DRM_ROOT=%CD% (сам репо); studio.sh — ROOT по умолчанию = папка репо (tools/..). update.bat — `git fetch --prune origin '+refs/heads/*:refs/remotes/origin/*'` (все ветки даже в single-branch клоне), lowSpeedTime=30.
- studio.sh: NET_OK=1 только если список веток получен из сети (ls-remote или API); per-game фолбэки (date_of/pub_of/ids0) ходят в API только при NET_OK=1, иначе — локальный git. Без сети: 4 API-запроса максимум, карточки из локальных refs.

## D42 — Волна 23 (видно, почему API пустой: HTTP-коды)
- ghapi.sh api() в curl-режиме пишет тело во временный файл и берёт `-w '%{http_code}'`; не-200 → в stderr «api <path> → HTTP <code>» (200 — данные есть). 403 = rate limit без токена (60/ч), 000 = сеть до api.github.com не ходит.
- Баннер панели ссылается на эти коды и на setenv-token.bat / gh.
- Локальные данные (ветки/даты/PUBLISH.md/Game.lua) от сети не зависят — после update.bat всегда есть.

## D43 — Волна 24 (данные панели через git, когда API недоступен)
- Идея: nightly.yml (на main, с GITHUB_TOKEN) запускает `tools/export-data.sh` → `panel-data.json` (generated_at, branches+sha+date, prs, runs, issues) и кладёт в ветку gh-pages рядом со status-страницей.
- Панель: если API-вызовы пустые, studio.sh читает `refs/remotes/origin/gh-pages:panel-data.json` через `git show` (update.bat тянет все ветки, включая gh-pages) и заполняет prs/runs/issues/ветки/даты из него. NET_OK=1 при наличии gd. Без api.github.com и без gh — PR/CI/даты всё равно видны (с задержкой до nightly-прогона).
- Первый ночной прогон создаст gh-pages; до первого ночного прогона фолбэка нет — тогда PR/CI = «—».

## D44 — Волна 25 (gh-pages запущен вручную + фикс export-data.sh)
- export-data.sh не выставлял REPO → дамп был пустой; починено, перегенерирован panel-data.json с реальными данными (10 веток+даты, 12 PR, 100 runs, issues) и запушен в ветку gh-pages (ветка создана; nightly будет обновлять её в 03:00 UTC).
- studio.sh: в curl-режиме, если PR/CI пришли из gh-pages, в консоли печатается «PR/CI/даты взяты из gh-pages panel-data.json (сборка <generated_at>)» вместо красного баннера.
- Панель теперь не зависит от api.github.com: ветки/даты/PUBLISH — локальный git; PR/CI/issues — API (gh/PAT/curl) или gh-pages через git show.

## D45 — Волна 26 (self-healing gh-pages + подсказки по HTTP-кодам)
- studio.sh: если `refs/remotes/origin/gh-pages:panel-data.json` не найден локально — сам делает `git fetch origin gh-pages:refs/remotes/origin/gh-pages` (lowSpeed abort 8с) и читает снова; в консоли «gh-pages panel-data.json подтянут через git fetch».
- ghapi.sh: HTTP 401 → «токен DRM_GH_TOKEN невалидный», 403 → «rate limit, нужен PAT», остальное как есть. 000 = api.github.com недоступен — тогда gh-pages основной источник.
- Баннер при пустых PR/CI после фолбэка подсказывает: PAT (setenv-token.bat) или update.bat (fetch всех веток incl. gh-pages).

## D46 — Волна 27 (панель без python и без API: TSV из gh-pages)
- Корень прошлых «PR 0/CI 0»: разбор JSON шёл через python3, которого нет в PATH на машине пользователя; чисто-git части (даты, GO?) при этом работали.
- gh-pages теперь содержит panel-data.tsv (строки meta/branch/pr/run/issue с табами) — парсится через awk, без python. export-data.sh files пишет оба файла; nightly кладёт оба.
- studio.sh: если panel-data.tsv свежее 24ч (meta.generated_at) — API-запросы pulls/runs/issues/rate_limit вообще пропускаются, генерация ~2с; иначе API (gh/PAT/curl) с фолбэком на tsv/json. py() пробует python3, затем python. Без python в PATH — баннер с подсказкой установки; start.bat тоже проверяет.

## D47 — Волна 29 (PAT из файла ~/.ghrules.txt + заметка про rulesets)
- ghapi.sh: если DRM_GH_TOKEN не задан в env — читается из `$HOME/.ghrules.txt` (или `$USERPROFILE/.ghrules.txt`), обрезка CR/LF/пробелов. Токен идёт только в память процесса (Authorization header), никогда не выводится в логи и не попадает в репо (файл вне репо; CI secret-scan сканирует только файлы репо).
- setenv-token.bat: set + setx (текущее окно и новые); предупреждение, что перевыпуск PAT отзывает старый (401 в старом окне).
- Rulesets: на репо снят default-owner-approval (required_approving_review_count=0) — PR можно ready/merge без review; auto-ready.yml теперь отрабатывает; для squash auto-merge нужна галка [Allow auto-merge](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings) в Settings → General → Pull requests.

## D48 — Волна 30 (панель не падает ни от 401, ни от отсутствия API)
- ghapi.sh: список PAT-кандидатов (env DRM_GH_TOKEN, затем ~/.ghrules.txt); при HTTP 401 api() один раз повторяет запрос со следующим кандидатом ("пробую PAT из файла"). Токен — только в память, в логах маскируется.
- studio.sh: self-fetch gh-pages сначала в refs/remotes/origin/gh-pages, при неудаче — через FETCH_HEAD (`git fetch origin gh-pages`).
- Итог: панель заполняется либо живым API (валидный PAT), либо gh-pages через git — без gh, без python (TSV), даже при отозванном токене.

## D49 — Волна 31 (cmd-кавычки ломали fetch всех веток)
- В .bat одинарные кавычки — не группировка: git получал `'+refs/heads/*:refs/remotes/origin/*'` буквально, refspec не применялся, fetch тянул только main из конфига клона → локально не было ни vibe/g*, ни gh-pages → фолбэк данных не работал. Fix: двойные кавычки в update.bat. for /f in ('...') — ок, там одинарные правильные.
- studio.sh: self-fetch gh-pages теперь с echo результата (refspec → FETCH_HEAD фолбэк, при неудаче — явное сообщение про git-сеть).

## D50 — Волна 32 (полный снапшот CI + ссылки на настройки)
- export-data.sh: список игровых веток (GAMES) собирается один раз; после глобальной страницы runs (per_page=100) идут per-branch запросы `actions/runs?branch=$b&per_page=5` для каждой vibe/g* — в panel-data.tsv теперь run-строки для всех 10 игр. Раньше первая страница runs (main/gh-pages/dependabot) вытесняла g01/g02 → панель показывала «CI зелёных 8» при реальных 10/10 (live-проверка: у всех 10 веток последний run = success). ci_of (studio.sh) берёт первый = самый свежий run, дубли строк не влияют.
- studio.sh: новый раздел панели «7. Ссылки на настройки репо» — [Settings / Allow auto-merge](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings), [Rulesets](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/rules), [Actions secrets](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/secrets/actions), [Pages](https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/pages), [nightly.yml](https://github.com/dreamkinRU/-drm-ROBLOX-games/actions/workflows/nightly.yml), [PR](https://github.com/dreamkinRU/-drm-ROBLOX-games/pulls).
- gh-pages: panel-data.json + panel-data.tsv перегенерированы вручную (`sh tools/export-data.sh files`) и запушены — панель сразу показывает CI 10/10. Nightly (03:00 UTC) теперь тоже собирает полный снапшот.
- STEPS.md / DECISIONS.md: все упоминания настроек репо — со ссылками.

## D51 — Волна 33 (панель: публикация/монетизация, ссылки в карточках)
- studio.sh: в карточке PR → ссылка /pull/N, CI → ссылка на последний run (ciu_of; формат runs branch/conclusion/url общий для live API и gh-pages tsv); в карточке команда публикации `tools\publish.bat <slug> [unpublish]` + `opencloud.sh ver <slug>`; новый раздел «7. Публикация игр и монетизация» (ручной publish по ToS + Open Cloud-автоматика) со списком GO-игр (GO_LIST) и ссылками: Rojo docs, Open Cloud keys, Creator Dashboard, DevEx, Open Cloud docs; раздел «Ссылки на настройки репо» перенумерован в «8».
- Без изменений: схема panel-data.tsv (gh-pages не трогаем), замороженная ветка PR #11 (add0d18).
- Ручной publish в Roblox остаётся ручным всегда (ToS); автоматика — только Open Cloud после publish (publish/unpublish place, ver, LB/meta/backup, frenzy/notice/config).

## D52 — Волна 34 (CI/алерты — за кнопкой в шапке)
- studio.sh: секция «CI и алерты» (последние 12 run + открытые issues) теперь `display:none` и открывается кнопкой «CI · алерты» в header главной панели; бейдж `n_alerts = n_ci_fail + n_issues` (красный #dc2626 если >0, зелёный #16a34a если 0). KPI «CI зелёных» остаётся в ряду KPI. Тоггл — отдельный script-блок без зависимостей.
- Принцип: по умолчанию видны только KPI + карточки игр; детали CI/issues — по клику.

## D53 — Волна 35 (4 улучшения разом: P0-сортировка, чек-лист публикации, merge-ready, webhook-алерты)
- studio.sh: карточки получили data-атрибуты (slug/ci/pub/p0/date) + select сортировки (P0+алерты по умолчанию; P0_LIST = g01-star-forge g10-lucky-chests g03-egg-hatch); чек-лист публикации per game: секции «## N.» из docs/PUBLISH.md ветки (pub_of) → чекбоксы на game-<slug>.html, состояние в localStorage `drm-pub-<slug>`, прогресс «x/N» также в карточке главной (span.pubck-info); бейдж «merge: готов» когда PR green + mergeable.
- tools/merge-ready.sh + merge-ready.bat [--do]: список PR (open + последний run ветки success + mergeable=true) или squash-merge каждого; ветки опрашиваются per-branch (как в export-data.sh). Mutating-вызов — новый apip() в ghapi.sh (gh: `gh api --method PUT --input -`; curl: -X PUT -d с PAT-кандидатами, 401 → следующий токен; токен только в памяти).
- .github/workflows/ci-alert.yml: webhook-шаг теперь format-aware — Telegram (api.telegram.org, chat_id из secret DRM_ALERT_CHAT_ID), Discord ({"content":...}), прочее — Slack-формат ({"text":...}); secret не в `if` (через env), URL не логируется.
- Замороженная ветка PR #11 не тронута; схема panel-data.tsv не менялась.

## D54 — Волна 36 (кнопка «Обновить» в шапке + локальный loopback-сервер)
- tools/serve.py (stdlib only, ThreadingHTTPServer на 127.0.0.1:DRM_PORT=8377): /ping, /update (git fetch --prune origin +refs/heads/*:refs/remotes/origin/* + pull --ff-only — строго pull-only, push не делаем никогда), /regen (sh tools/studio.sh studio.html), / и статика файлов из корня репо с guard normpath().startswith(ROOT) от path traversal. Никаких внешних интерфейсов — только loopback.
- studio.sh: кнопка «🔄 Обновить» в шапке главной панели и game-страниц; JS: fetch /update → если updated → fetch /regen → location.reload(); иначе «уже свежая версия, build …»; при file:// (без сервера) — подсказка «открой через tools\start.bat». GET / регенерирует панель при смене sha.
- start.bat: при наличии python поднимает `start /min python tools\serve.py` и открывает http://127.0.0.1:%DRM_PORT%/; без python — прежнее открытие studio-v<build>.html.
- serve.py при занятом порте проверяет /ping: свой сервер — печатает URL и выходит; чужой процесс — выход с ошибкой.

## D55 — Волна 37 (фикс w36: cmd parse-time expansion + pyc в репо)
- start.bat: `%VAR%` внутри блока `if (...)` раскрывается при парсинге блока, а не при выполнении — `set "DRM_PORT=8377"` внутри блока не помогал, и браузер получал `http://127.0.0.1:/`. Fix: `PORT`/`DRM_PORT` считаются на верхнем уровне до всех блоков; внутри блоков используем `%PORT%`. Поднятие сервера ждём явно: `tools\wait-serve.bat` → `tools\ping_port.py` (/ping, 10×1с); успех → открываем URL, неудача → фолбэк на файл `studio-v<build>.html`. Без python — сразу файл.
- serve.py: env `DRM_SKIP_GEN=1` пропускает генерацию при старте (start.bat уже сгенерировал studio.html); LAST["sha"] инициализируется всегда.
- Репозиторий: удалён `tools/__pycache__/serve.cpython-312.pyc` (артефакт локального py_compile), `.gitignore` += `__pycache__/` + `*.pyc`. Правило: python-проверку в этом репо делать через `ast.parse`, не `py_compile`.

## D56 — Волна 38 (фикс w36: кнопка «Обновить» при file:// и отсутствии python)
- Диагноз по скриншоту: панель открыта как файл → fetch('/update') падает → catch. Причина: python не в PATH на машине пользователя → start.bat ушёл в фолбэк на studio-v<build>.html.
- Fix: tools\serve.bat (отдельный лаунчер сервера, видимое окно, Поиск python: PATH + %LOCALAPPDATA%\Programs\Python\Python3* + %ProgramFiles%\Python3* + (x86)); start.bat — тот же доп. поиск. Без Python панель остаётся файлом, кнопка внятно подсказывает.
- serve.py: git() ходит с GIT_TERMINAL_PROMPT=0 и GIT_OPTIONAL_LOCKS=0 (промпт логина не может подвесить /update в невидимом окне); /update возвращает поле log (хвост stderr/stdout fetch+pull) — видно в подсказке кнопки.
- JS кнопки (главная + game): фидбэк на самой кнопке («🔄 проверяю...» → «🔄 old → new» / «🔄 build»), AbortController 180с, в catch — HTTP-статус и подсказка про serve.bat; текст с прямым слэшем tools/serve.bat (в JS-строке обратный слэш съедался: toolsstart.bat).

## D57 — Волна 39 (диагностика «Failed to fetch»: file:// vs мёртвый сервер)
- Симптом: кнопка «Обновить» → «ошибка: Failed to fetch». fetch падает на file:// (или если сервер умер после открытия страницы). Fix: в note ошибки добавлен location.href — сразу видно, откуда открыта панель.
- start.bat: сервер стартует через `cmd /c "... serve.py >> logs\serve.log 2>&1"` (лог в logs/, уже в .gitignore); при фейле wait-serve.bat лог печатается в консоль перед фолбэком на файл. Поиск python расширен: %LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe/python.exe (Microsoft Store) — в start.bat и serve.bat.
- serve.py: main() обёрнут в try/except с traceback → попадает в serve.log.

## D58 — Волна 40 (настоящий python vs заглушка Store + лог в serve.bat)
- Симптом: serve.bat печатал «Python» и «Сервер не поднялся», окна serve.py не было, logs\serve.log не создавался. Причина: `where python3` находил заглушку `%LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe` (Microsoft Store alias), которая открывает Store вместо запуска скрипта; serve.bat не вёл лог вовсе.
- Fix: в start.bat и serve.bat подпрограмма `:findpy` — кандидат принимается только если `"%~1" -c "import sys; print('OKPY')"` выводит OKPY (заглушка отсекается). serve.bat: сервер стартует в отдельном окне через `cmd /c "... serve.py >> logs\serve.log 2>&1 & type logs\serve.log & pause"` — окно не исчезает, лог и в окне, и в файле.
- start.bat: та же :findpy; при фейле wait-serve лог из logs\serve.log печатается в консоль.

## D59 — Волна 41 (фикс: wait-serve.bat запускался через python)
- Баг: в start.bat/serve.bat было `"%PY%" tools\wait-serve.bat ...` — .bat уходил в python как скрипт (SyntaxError на U+2014 в REM-строке), wait-serve всегда падал, сервер казался «не поднявшимся». Fix: `call tools\wait-serve.bat "%PY%" %PORT%`.
- Заодно: serve.py стартует с `-u` (окно drm-serve сразу показывает вывод, без буферизации при redirect); окну start дан титул «drm-serve»; wait-serve.bat получил `chcp 65001`; путь лога — logs\serve.log в корне репо (cd /d %~dp0..), а не в tools\.

## D60 — Волна 42 (окно drm-serve пустое / нет logs: serve.py сам пишет лог)
- Причина пустого окна: `start "drm-serve" cmd /c ""%PY%" -u tools\serve.py >> logs\serve.log ..."` — кавычки+redirect в cmd /c ломали команду, redirect не срабатывал. Fix: serve.py получил log() — print(flush=True) + append в <ROOT>/logs/serve.log; .bat запускают `start "drm-serve" "%PY%" -u tools\serve.py` напрямую (окно живое, лог дублируется в файл). /update и /regen тоже логируются, падения — с traceback в лог.
- Панель: в шапке при http-режиме note «сервер <host>» (location.protocol), при file:// кнопка сразу подсказывает про serve.bat.
- Путь лога всегда <корень репо>/logs/serve.log (serve.bat делает cd /d %~dp0..).

## D61 — Волна 43 (публикация только по кнопке + QA-кнопка)
- Принцип зафиксирован: публикация/снятие — ТОЛЬКО по явному действию пользователя. В панели per-card кнопки «Опубликовать»/«Снять с публикации» → fetch /publish?g=<slug>&op=... на serve.py → run_tool(["opencloud.sh", op, slug]). Гварды: SLUG_RE ^g\d{2}-[a-z0-9-]+$, op ∈ {publish, unpublish, ver}, обязателен ROBLOX_CLOUD_KEY в env процесса сервера (иначе ok=false с подсказкой, ничего не выполняется), timeout 60с, вывод в ответе и в logs/serve.log. В file://-режиме кнопки пишут «нужен сервер, tools/serve.bat».
- Авто-публикации нет нигде: CI/nightly только считают GO/NO-GO и данные; schedule-update.bat publish — ручной opt-in. В панели раздел 7: «Ничего не публикуется автоматически».
- Кнопка «QA» в шапке → /qa → qa-all.sh (timeout 180с), результат — последняя строка вывода в updNote.

## D62 — Волна 44 (фикс стиля pub-кнопок + тултипы с результатами)
- Баг стиля: pub-кнопки `<button class="btn pub-btn">` — .btn дал accent-фон, а длинный текст «Снять с публикации» без white-space:nowrap рос в высоту и ломал flex-ряд карточки. Fix: `button{font:inherit}` + `.pub-btn` outline (background var(--bg), border var(--border), nowrap, hover accent, :disabled opacity) — объявлен после .btn, выигрывает по порядку при равной специфичности.
- Тултипы: начальный title у pub-кнопок и QA = «что делает»; после клика JS пишет результат в b.title (видно при наведении) и в #updNote. QA: title = состав qa-all.sh (lua_check + secret-scan + структура, ~10-30с) + где смотреть результат.

## D63 — Волна 45 (один файл: update + restart сервера без окон)
- start.bat стал единой точкой входа (паттерн из drmMoneyMaker): self-copy в %TEMP%\drm_start_run.bat и re-exec (git pull перезаписывает запущенный .bat на диске) → `git fetch --prune origin "+refs/heads/*:refs/remotes/origin/*"` + `git pull --ff-only` (двойные кавычки в cmd!) → генерация панели → `:findpy` → стоп старого сервера по `.drm-serve.pid` (taskkill /F), фолбэк — powershell Get-CimInstance по CommandLine LIKE '%serve.py%' → `start /b "" python -u tools\serve.py >nul 2>&1` (без окна; serve.py сам пишет logs\serve.log и .drm-serve.pid) → wait-serve (/ping) → `start "" http://127.0.0.1:%PORT%/`.
- Fallback: нет python или сервер не поднялся → открывается studio-v<build>.html, лог печатается. watch-режим сохранён: `start.bat watch 60`.
- serve.py: пишет pid в <ROOT>/.drm-serve.pid после bind; .gitignore += .drm-serve.pid. serve.bat — отладочный вариант с видимым окном.

## D64 — Волна 46 (start.bat в корне, tools/ без .bat-лаунчеров)
- Единый вход: `start.bat` в корне репо. Если tools\studio.sh отсутствует (чужая ветка) — сам `git checkout main` + `pull --ff-only`. Далее: self-copy в %TEMP%\drm_start_run.bat (pull перезаписывает запущенный .bat) → fetch +refs/heads/* + pull --ff-only → генерация панели → :findpy → taskkill старого serve.py по .drm-serve.pid (фолбэк powershell по CommandLine LIKE '%serve.py%') → `start /b "" python -u tools\serve.py >nul 2>&1` (без окна; лог и pid пишет сам serve.py) → ping-цикл через tools\ping_port.py → браузер http://127.0.0.1:%PORT%/. Фолбэк — studio-v<build>.html.
- tools/: удалены все *.bat кроме setenv-token.bat и setenv-universe.bat (секреты вне репо). tools/*.sh, *.py НЕ тронуты — их используют .github/workflows (nightly: sh -n tools/*.sh, export-data.sh, qa-all.sh) и serve.py.
- Тексты панели/README/STUDIO/STEPS: ссылки tools\*.bat заменены на start.bat (корень) / sh tools/*.sh.

## D65 — Волна 47 (фикс self-copy в start.bat)
- Баг: после re-exec копии из %TEMP% команда `cd /d "%~dp0"` вела в TEMP, а не в репо → git: "not a git repository". Fix: `set "DRM_ROOT=%~dp0"` выполняется ДО self-copy (переменные среды наследуются копией), `cd /d "%DRM_ROOT%"` — после.
- tools\update.bat удаляется собственным `git pull` во время выполнения ("The batch file cannot be found") — ожидаемо, единственный вход теперь `start.bat` в корне репо.

## D66 — Волна 48 (кнопки шапки: единый стиль, результат только в тултипе)
- Кнопки шапки (#themeBtn/#ciBtn/#updBtn/#qaBtn) — единый стиль через общий CSS; раньше #qaBtn был без стиля (белая «дефолтная» кнопка).
- Результаты нажатий (QA, publish/unpublish, «Обновить») — только в `title` кнопки → нативный тултип при наведении. Убраны записи в строку статуса `#updNote` (длинный текст ломал шапку); сам #updNote обрезан CSS.
- «Обновить» не меняет свой лейбл на build — build и так виден в шапке; при «уже свежая версия» build и последняя строка git-log идут в тултип.

## D67 — Волна 49 (кастомные тултипы data-tip, превью у CI-кнопки, точка сервера)
- Нативный `title` заменён на `data-tip` + CSS `[data-tip]:hover::after` — тултип не обрезается браузером, многострочный, до 320px. Все результаты кликов (QA/publish/Обновить) идут только в data-tip; строка `#updNote` — только короткие статусы во время обновления.
- Кнопка «CI · алерты»: data-tip со сводкой «CI: зеленых X/10, падений N, открытых issues M» (считается при генерации, `$ci_tip`); клик по-прежнему раскрывает панель.
- Текст «сервер host» убран из шапки; вместо него точка `#srvDot`: серая в file://, при http дергается `/ping` → зеленая (в тултипе адрес + build) / красная. На главной и на всех game-страницах.

## D68 — Волна 50 (авто-refresh 120с с выключателем, чипы-фильтры, sticky header/footer со статистикой, pin-тултипы, чистка карточек)
- Publish-команды (`sh tools/opencloud.sh publish …`) убраны из карточек игр — действия только кнопками (в разделе ручных шагов команды остаются как документация).
- Авто-обновление: кнопка «⏱ авто» в шапке, по умолчанию вкл, состояние в localStorage (`drm-autoref`). Каждые 120с (только http, не когда вкладка скрыта) → `/update`; если build сменился → `/regen` + `location.reload()`. Ничего не публикует — только pull --ff-only + перегенерация панели.
- Фильтры-чипы рядом с поиском: все / P0 (`data-p0`) / CI красный (`data-ci=failure`) / не GO (`data-pub!=GO`); работают вместе с текстовым поиском.
- `header` и `footer` — `position:sticky` (шапка сверху, подвал снизу со сводной статистикой: сборка, build, игр/PR/CI/issues/алертов, источник api).
- Тултипы: `[data-tip].pin::after` — «липкий» режим для pub-кнопок (результат клика виден и после отвода мыши; снять — клик в другом месте или Esc).

## D69 — Волна 51 (модалка игры, тултип на PR, история build в подвале, пульс-алерты)
- «синк: не склонировано» = у игры нет отдельного локального клона-папки с .git; ветка живёт в этом репо. Подпись заменена на «ветка в этом репо».
- Строка «ветка/в репо/коммит» убрана из тела карточки → `data-tip` на ссылке PR (`ветка … · в репо … · коммит … · PR #N`).
- Модалка по игре: hover (200мс) или клик по названию → overlay с `.gdata` из карточки: статусы, Описание (README.md ветки, первые 25 строк), Идеи (docs/IDEAS.md, 15 строк), ссылки. Чтение — local git → sha → API (`md_of`), HTML-escape в `md_html`. Закрытие: ✕, клик по фону, Esc.
- Подвал: build стал кнопкой `#buildBtn`, клик → `#buildHist` (последние 10 коммитов `git log`, server-side, экранировано).
- Живые алерты: `n_ci_fail>0` → карточки с failure получают класс `alert` (пульс красной рамкой), бейдж CI — класс `pulse` (пульс scale).

## D70 — Волна 52 (вкладка «Рынок Roblox»: чужие игры, жанры, CCU/визиты)
- Источники (публичные, без ключа): `apis.roblox.com/explore-api/v1/get-sorts` + `get-sort-content` (топ-списки: universeId, rootPlaceId, name, playerCount, голоса, genreL1) и `games.roblox.com/v1/games?universeIds=` (visits — всего визитов, playing, favoritedCount, genre).
- Прокси в serve.py: `GET /rbx?h=explore|games&u=<path>` — whitelist путей, запрет `..`, кэш 300с в памяти, timeout 15с, лог. Сервер по-прежнему только 127.0.0.1 — наружу ничего не торчит.
- DAU/WAU Roblox не публикует → панель сама семплит ΣCCU топа раз в 60с в localStorage (`drm-ccu-hist`, хранение 7 дней) и рисует тренд + min/max/avg за 24ч/7д. Честная оговорка прямо во вкладке.
- Рынок считается по топ-списку Discover (выбор сорта в селекте), жанры агрегируются по `genreL1` с барами ΣCCU и Σvisits.

## D71 — Волна 53 (вкладки «игры/рынок», стиль кнопок, робастный селект)
- Навигация шапки — вкладки: «🎮 игры» (#tabGames) и «📊 рынок» (#mktBtn) переключают контейнеры #viewGames/#viewMkt; активная вкладка подсвечена (`.on` = акцентный фон). Кнопки получили единый стиль шапки.
- Селект списков Roblox: фильтр `contentType==="Games"`, фолбэк — все кроме `filters*`; если селект пуст — повторная загрузка при каждом открытии; после успешной загрузки первый сорт авто-выбирается и `loadTop()` вызывается сам.
- Проверено вживую: get-sorts → 5 игровых сортов (top-trending, up-and-coming, top-playing-now, fun-with-friends, top-revisited); get-sort-content → `games[]` (universeId, rootPlaceId, name, playerCount, голоса, genreL1).

## D72 — Волна 57 (тосты вместо строки статуса, адаптив, 3 дизайн-макета, фикс SSL-цепочки)
- Сообщения больше не ломают шапку/вёрстку: глобальный `window.drmToast(msg,type)` → fixed-блок `#toasts` справа снизу, тост живёт 6с и плавно скрывается (opacity/transform, потом remove). note() в upd-блоках теперь вызывает drmToast; результаты QA/pub — и в тултип (pin), и кратким тостом.
- Адаптив: `@media (max-width:860px)` — шапка переносится, карточки в 1 колонку, KPI компактнее, #updNote скрыт, таблицы (#mktTable/#ciPanel) со скроллом по X. Футер sticky + body flex-column — всегда прижат к низу.
- SSL на Windows: CERTIFICATE_VERIFY_FAILED приходил завёрнутым в URLError, поэтому except ssl.SSLError не ловил. Теперь цепочка контекстов: certifi.where() → create_default_context() → unverified; каждый фейл логируется (`ctx#N fail`).
- 3 варианта интерфейса — живые HTML в `docs/design/`: v1 «Неон-аркада» (dark + градиенты), v2 «Светлый SaaS» (airy light), v3 «Компактный дашборд» (плотный моноширинный). Картинки в чат вставлять нельзя — макеты открываются в браузере.

## D73 — Волна 58 (тема «Неон-аркада» по умолчанию)
- Выбран вариант 1 из docs/design. Дефолт `data-theme="dark"` на main и game-страницах; светлая тема доступна переключателем (localStorage `studio-theme` имеет приоритет).
- Неоновая тёмная палитра: bg #07090f, card #0e1220, accent #22d3ee, accent2 #a78bfa; фон — два радиальных градиента (фиолет/циан); шапка — полупрозрачная + backdrop blur; логотип и KPI-числа — градиентный текст (background-clip); карточки hover: подъём + cyan glow; .btn — градиент; вкладки-пилюли; genre-бары — градиентная заливка; статус-точки светятся (box-shadow currentColor).

## D74 — Волна 63 (вкладка «Настройки» + переключаемые скины)
- Скин — это `data-skin` на `<html>`: `neon` (дефолт, тёмный неон), `light` (SaaS), `compact` (плотный терминальный). Тема (data-theme) выводится из скина: light→light, остальные→dark.
- Все неоновые CSS-правила (w58–w60) переведены с `[data-theme="dark"]` на `[data-skin="neon"]` — скины взаимно исключаются сами по себе; compact/light добавляют свои переопределения в конце блока.
- Выбор: карточки в «⚙️ Настройки → 🎨 Скин» (с превью) или кнопка в шапке (цикл neon→light→compact). localStorage `studio-skin`; legacy `studio-theme=dark` мигрирует в neon.
- Вкладки шапки: игры/рынок/настройки — общий `show(id)` переключает `#viewGames/#viewMkt/#viewSet`.

## D75 — Волна 64 (неон «в полную мощь», анимация)
- Причина: реальный неон-скин был слабе AI-мокапа; усиливаем до уровня «как на картинке».
- Техника: анимированная conic-рамка через @property --ng + @keyframes ngspin (работает в Chrome/Edge; в старых браузерах — статичный градиент, без анимации).
- Движущаяся cyber-сетка фона (background-position bgdrift 22с), анимация градиент-текста логотипа (ngflow 7с).
- Свечение усилено всех элементов: header/footer inset-линия + glow, .btn hover glow до 50px, KPI 30px, card hover -3px, tooltips/toasts/modal с неоной рамкой, скроллбар градиентный, card.alert — вращающаяся красная рамка 3с.
- Буст добавлен в оба CSS-блока генератора (панель + game-страницы), в конце каждого блока (перекрывает ранее правила). #viewSet включён в flex-правиле во всех видов (футер прилипает низу и на вкладке ␩етойки).

## D76 — Волна 65 (скин «Референс» по вложению)
- Вложение читается напрямую из sandbox (analyze_image), доп. скилл не понадобился — картинки-аплоады доступны по file:///mnt/vibefs/uploads/...
- Новый скин `ref` (4-й): bg #121212, card #1a1a1a/#1e1e1e, border #2a2a2a, radius 6–10px, без сетки/glow; логотип через spans lg-a/lg-b/lg-c/lg-d (#8a2be2/#00bfff/#7cfc00/muted) — для других скинов градиент-текст .logo остаётся как был.
- KPI: per-nth-child цветной border+glow (#9d4edd/#00ff88/#ff6b35/#ffd700) + цветные цифры 24px; активная вкладка #4b0082; кнопки шапки border:0 transparent; .btn #8a2be2 radius 4px; pub-btn ghost.
- Дефолт data-skin=ref (оба html-тега); миграция: stored neon → ref один раз (флаг drm-skin65), ручной выбор пользователя сохраняется. SKINS=[ref,neon,light,compact]; кнопка в шапке циклически по 4. neon/light/compact — прежние карточки, не тронуты.

## D77 — Волна 66 (акцент «Референса» → синий #00bfff)
- Пользователь: фиолетово-розовый (#9d4edd/#8a2be2/#4b0082) на тёмном фоне выглядит "розовеньким" — выбран синий #00bfff.
- Перекрашено только внутри [data-skin="ref"] (+sw-ref): --accent #00bfff, --accent2 #7cfc00; .btn #00bfff с тёмным текстом #06121a, hover #00a3e0; вкладка/chip #0284c7; KPI-1 rgba(0,191,255,*); card hover #00bfff; pub-btn hover #00bfff/#7dd3fc; .skin.on #0b2437; toast/skrollbar/gbar #00bfff; code #7dd3fc.
- Логотип: lg-a (drm) #e8e8e8, lg-b (AIcu) #00bfff, lg-c (Studio) #7cfc00 — фиолет из логотипа убран.
- Не тронуты: семантические цвета (CI green #00ff88, P0 orange #ff6b35, ROI yellow #ffd700, ошибки #ff5555) и остальные 3 скина.

## D78 — Волна 67 (анти-висяк /update)
- Причины виса мастера обновлений на Windows: (1) git pull/fetch открывает pager (less) в cmd и ждёт клавишу; (2) Git Credential Manager показывает GUI-промпт, который GIT_TERMINAL_PROMPT=0 не глушит; (3) параллельные /update (кнопка + авто 120с) → index.lock; (4) ls-remote без env/таймаута.
- Лечение: serve.py git() env = GIT_PAGER=cat, PAGER=cat, GCM_INTERACTIVE=never, GIT_CONFIG_COUNT=1 + credential.helper= (пустой), GIT_TERMINAL_PROMPT=0, GIT_OPTIONAL_LOCKS=0; subprocess timeout → TimeoutExpired ловится, возвращается returncode=-1 «TIMEOUT …». UPDATE_LOCK (threading.Lock, acquire(blocking=False)) → второй /update сразу {busy:true}; do_update обёрнут в try/finally release. remote_sha → git(ls-remote, timeout=15).
- JS панели (оба блока): ответ d.busy → кнопка: тост «обновление уже выполняется — подожди…» и возврат исходного label; авто-тик: тихий return. start.bat: set GIT_TERMINAL_PROMPT/GCM_INTERACTIVE/GIT_PAGER/PAGER после cd /d.
- Правило не менялось: pull-only, push никогда; dirty tree не трогаем.
