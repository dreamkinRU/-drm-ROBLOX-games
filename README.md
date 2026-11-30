# Roblox-студия — 10 игр (g01–g10) + панель управления

Продукт: портфель из 10 Roblox-игр — каждая на своей ветке `vibe/gXX-...-adb8c0` (draft PR #1–#10) — и **панель управления играми** `tools/studio.sh` → `studio.html` (светлая/тёмная тема, карточка по каждой игре: ветка, PR, CI, синк, чек-лист публикации). На Windows: `tools\update.bat` (обновление, только pull) и `tools\start.bat` (открыть панель). Запуск и правила — в [docs/STUDIO.md](docs/STUDIO.md).

Это **не** менеджер GitHub-репозиториев: панель считает «проектами» ветки этого репо (игры g01–g10). Эксперимент с мониторингом/синком внешних репо живёт в замороженном PR #11 и в продукт не входит.

## Панель управления играми (Studio Panel)
- `sh tools/studio.sh [out.html]` — генерирует `studio.html`: KPI (игры, PR, зелёные CI), карточки g01–g10 (ветка, PR №, статус CI, локальный синк, бейдж публикации GO/NO-GO, ссылки на ветку и `docs/PUBLISH.md`), чек-лист ручных шагов владельца (ID монетизации, Play Solo, Publish, реклама, DevEx). Тема светлая/тёмная — кнопкой в шапке, запоминается в localStorage.
- `tools\start.bat` — генерация + открытие панели на Windows. Сам находит `sh.exe` из Git for Windows (PATH или стандартные пути установки); нужен установленный Git for Windows.
- `tools\update.bat` — обновление **только этого репо**: `git fetch` + `pull --ff-only` текущей ветки, без push.
- Per-game публикация апдейтов / снятие с публикации (Open Cloud): `tools\publish.bat g01 [unpublish]` или `sh tools/opencloud.sh publish|unpublish g01`; первая публикация — вручную в Studio (`docs/PUBLISH.md` на ветке игры). Соседние папки не трогает.
- Данные панели: ветки/PR/CI — через `gh` по этому репо; локальный статус синка — git в `DRM_ROOT`. Метрики D1/D7/конверсия — прочерки до ручного подключения в Creator Hub.
- Внутри панели — пошаговые инструкции (спойлеры) по всем шагам; чек-лист публикации каждой игры: `docs/PUBLISH.md` на ветке игры.
- Пошаговый гайд по всем шагам (Windows): [docs/STEPS.md](docs/STEPS.md).
- Монетизация и эксперименты (журнал, законные рычаги, ввод денег/ROI): [docs/MONETIZATION.md](docs/MONETIZATION.md).
📖 **Полное руководство «с нуля до вывода денег» (установка Roblox/Studio, публикация из GitHub, мониторинг, DevEx): [docs/FULL_GUIDE.md](docs/FULL_GUIDE.md)**


## Состав проекта
- `src/Core.lua` → вставить в **ReplicatedStorage** (ModuleScript)
- `src/ClientUI.lua` → вставить в **StarterPlayerScripts** (LocalScript)
- `src/Game.lua` → вставить в **ServerScriptService** (Script)
- `icon.png` → иконка, сгенерированная в чате (сохранить как `icon.png`, загрузить в Configure → Icon)

## Пошаговая публикация любой игры
1. Вставить 3 скрипта по местам выше.
2. Создать объекты мира, перечисленные в README игры (Checkpoints/Finish и т.п.).
3. Creator Dashboard → создать Game Pass и Developer Products → подставить их ID в `Game.lua` (`Core.PassId`, `Core.OnProduct`) вместо нулей.
4. Play Solo → проверить → File → Publish to Roblox (Playable, цена 0, uncopylocked).
5. Configure → Icon + 3 Thumbnails.
6. Реклама: Sponsored Experience, бюджет 100–500 R$. Цель в аналитике: D1 retention ≥ 30–40%.

## Монетизация → вывод денег (DevEx)
Game Pass (постоянный перк) + Developer Products (расходники) + Premium Payouts (автоматически за время Premium-игроков).
Вывод: минимум 30 000 Earned Robux, возраст 13+ (до 18 — согласие родителя), верифицированная почта, DevEx Portal, налоговая форма W-9/W-8. Курс $0.0038 за 1 Robux (для US-игроков 18+ — $0.0054), выплата раз в календарный месяц через Creator Hub → Finances → Cash Out.

## Ветки
- игры (по одной на игру): `vibe/g01-star-forge-adb8c0` … `vibe/g10-lucky-chests-adb8c0`
- панель управления: `vibe/studio-panel-2fbc9b` (tools/studio.sh, update.bat, start.bat, docs/STUDIO.md)

## Портфель
| # | Игра | Жанр | Цикл | Монетизация | Объекты мира |
|---|------|------|-------|-------------|--------------|
| g01 | Звёздная кузня | кликер | клик → монеты → апгрейды | Pass x2, продукт автокликер | — |
| g02 | Лавовый подъём | обби | чекпоинты → финиш | продукт «чекпоинт», Pass | Checkpoints, Finish |
| g03 | Яйцеклад | симулятор яиц | вылупление → питомцы | продукты «яйца» 3 тира, Pass x2 | — |
| g04 | Фабрика звёзд | тайкун | машины → груз → продажа | продукты «машины», Pass | CargoZone |
| g05 | Башни звёздного фронта | tower defense | волны врагов → башни | продукты «башни» 3 тира, Pass | Path (1..N) |
| g06 | Пиццерия | симулятор | заказы → доставка | продукты «печь», «курьер» | — |
| g07 | Побег из Серой башни | escape | ключи → дверь | продукт «отмычка», Pass x2 награда | ExitDoor |
| g08 | Арена | PvP | бои → убийства | продукт «меч x2», Pass | арена |
| g09 | Неоновый гран-при | гонки | чекпоинты по порядку → таймер | продукт «нитро», Pass | RaceCP (1..N) |
| g10 | Сундуки удачи | казуал | открыть сундук → награда | продукт «золотой ключ», Pass x2 | сундук-декор |
