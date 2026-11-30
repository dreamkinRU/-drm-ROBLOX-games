# MONETIZATION — деньги и эксперименты (весь упор на бабки)

Правила-ограничения (обязательны, см. docs/DECISIONS.md §6):
- **Без лутбоксов/рулетки на реальные деньги** (436-ФЗ). Монетизация только: **Game Pass + Developer Products + Premium Payouts** (выплаты за Premium-время, автоматом).
- Publish, настройка Creator Dashboard, DevEx Cash Out — **только руками владельца** (ToS Roblox, cookie-автоматизация = бан).
- Секреты (Open Cloud ключ и т.п.) — только в env / OS secret store, никогда в репо (CI сканирует).

## Рычаги, уже встроенные в игры (src/Game.lua, все 10 веток)
- **A/B цена магазина**: `sh tools/opencloud.sh config g01 '{"shopMult":1.2}'` → `_G.DRMCFG.shopMult` → цена через `_G.drmPrice` на сервере без рестарта. Счётчики покупок по вариантам `ab_buys_*` пишутся в meta каждые 60с.
- **ServerFrenzy**: `sh tools/opencloud.sh frenzy g01 60` (множитель `frenzyMult` через тот же config) или расписание `tools\schedule-update.bat frenzy g01 20:00 60`; разово — `tools\frenzy.bat g01 60`.
- **Объявления**: `sh tools/opencloud.sh notice g01 "текст"` — всем игрокам на всех серверах.
- **Промо-denь**: `day_code` в meta (видно через `opencloud.sh stats g01`).
- **Анти-cheat метрики**: `flags` (>50k монет/мин) в meta.
- **Метрики/лидерборд/бэкапы**: `sh tools/opencloud.sh stats g01`, `lb g01 10`, `backup g01` (ротация: хранятся последние `${DRM_BACKUP_KEEP:-30}` файлов на игру). Тренды по бэкапам — спарклайны на `game-<slug>.html` в панели.

## Где фиксировать деньги
- Панель → карточка игры → «Игра →» → блок «Деньги / ROI»: ввод `sp` = потрачено на рекламу (R$), `ea` = Earned Robux; хранится в localStorage `drm-money-<slug>`.
- Сводный ROI по портфелю — KPI «ROI портфеля» на главной панели (сумма по всем играм).
- Курс: 1000 R$ ≈ 3.5$ (Sponsored Experience) · 1 Earned Robux ≈ 0.0038$ (DevEx) · ROI = Earned$ / Ad$.

## Журнал экспериментов (дополняем, фиксируем ВСЁ)
| Дата | Игра | Эксперимент | Метрика | Результат | Решение |
|---|---|---|---|---|---|
| 2026-__-__ | g01 | shopMult 1.0 vs 1.2 | ab_buys_*, Earned/день | … | … |
| 2026-__-__ | g10 | frenzy 20:00 vs 21:00 | coins_online, peak | … | … |

## Ручные шаги (не автоматизируются)
- Creator Dashboard: создание Game Pass (199 R$) → `Core.PassId`, Developer Products (99/299 R$) → `PROD_*` в Game.lua, значки → `BADGES` в Pro.lua; иконка + 3 превью.
- Реклама: Sponsored Experience, бюджет 100–500 R$/день (крепится руками).
- DevEx: при 30 000+ Earned Robux, 18+, W-9/W-8 → Finances → Cash Out (раз в месяц, вручную владельцем).
