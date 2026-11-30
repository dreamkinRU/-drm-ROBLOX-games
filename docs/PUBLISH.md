
## 0. Быстрый импорт в Studio (Rojo)
Установи Rojo (rojo.space) → в Studio открой `default.project.json` из корня этой ветки → Sync — скрипты встанут сами: Core → ReplicatedStorage (ModuleScript), ClientUI → StarterPlayerScripts (LocalScript), Game/Extras/Pro/Admin(/Event) → ServerScriptService (Script).

# PUBLISH checklist — g05 — Башни звёздного фронта (tower defense) (g05-tower-defense)

Ветка: `vibe/g05-tower-defense-adb8c0` · CI: зелёный (secret-scan + lua QA + структура) · QA: `python3 tools/lua_check.py src/*.lua` = OK

## 1. ID монетизации (сейчас заглушки 0)
- `src/Game.lua`: `Core.PassId = <ID Game Pass>` (Creator Dashboard → Game Pass).
- `PROD_COINS` / `PROD_PACK` = ID Developer Products (Creator Dashboard → Developer Products).
- `src/Pro.lua`: `BADGES.* = <ID значков>` (BadgeService), если значки заведены.

## 2. Play Solo (ручной QA в Studio)
- Без ошибок в консоли; покупки обёрнуты в pcall; save/load работает (DataStore `Game_g05-tower-defense`).
- Прогресс: основной цикл игры, шоп, квесты, ивенты, админ-команды (!give/!reset/!event/!save).

## 3. Публикация
- File → Publish to Roblox: **Playable, цена 0, uncopylocked**.
- Configure → Icon (icon.png) + 3 Thumbnails.

## 4. Реклама и метрики
- Sponsored Experience: 100–500 R$ (бюджет $100/игра — BUDGET.md).
- Цели: D1 ≥ 30–40%, D7 ≥ 20%, конверсия покупок 2–5%, Earned Robux.
- DevEx: при 30 000+ Earned Robux, 18+, W-9/W-8, DevEx Portal → Cash Out (Creator Hub → Finances).

## 5. Compliance (docs/COMPLIANCE.md)
- Без ПДн (только UserId), без лутбоксов/рулетки, монетизация — только Game Pass / Developer Products / подписки Roblox.

## 6. После публикации
- PR ветки в main готов к review; метрики смотреть в Creator Hub → Analytics.
