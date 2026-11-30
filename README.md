# Roblox Game Portfolio — 10 игр

📖 **Полное руководство «с нуля до вывода денег» (установка Roblox/Studio, публикация из GitHub, мониторинг, DevEx): [docs/FULL_GUIDE.md](docs/FULL_GUIDE.md)**

Каждая игра — в `games/gXX-...`: самодостаточный проект.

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

## Ветки (по одной на игру)
`vibe/g01-star-forge-adb8c0` … `vibe/g10-lucky-chests-adb8c0`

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
