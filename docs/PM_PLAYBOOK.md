# PM Playbook — управление проектом (GitHub + AI-агент)
Цель: владельцу не нужно следить за агентом вручную — контроль = 2 минуты по tools/check.sh или зелёная галочка CI.

## 1. Структура репозитория
- `main` — документация, CI, QA-инструменты: README, BOARD.md, QA.md, MONETIZATION.md, BUDGET.md, LIMITS.md, docs/DECISIONS.md (ADR D1–D21), docs/AUTOPUBLISH.md, docs/PM_PLAYBOOK.md, tools/{lib.sh,check.sh,sync.sh,projects.sh,lua_check.py}, .github/workflows/ci.yml
- 10 веток `vibe/gXX-...-adb8c0` — по одной игре (код в src/, docs/ROADMAP.md, docs/COMPLIANCE.md)
- 10 draft PR #1–#10 — витрина/ревью каждой игры в main

## 2. Роли
**AI-агент (автономно, без подтверждений):** спринты кода по веткам; QA (lua_check) перед каждым push; мониторинг и починка CI; обновление BOARD/DECISIONS; коммиты от имени менеджера разработки.
**AI-агент НИКОГДА не делает:** не принимает/не хранит секреты (cookie .ROBLOSECURITY, API-ключи, пароли), не публикует в аккаунт владельца, не нарушает ToS Roblox (читы, продажа R$ вне платформы, лутбоксы на деньги для детей), не тратит деньги.
**Владелец (вручную, нужен его аккаунт):** Roblox Studio — вставка скриптов, мир, ID pass/products, Play Solo, Publish; покупки ассетов по BUDGET.md; DevEx-выплаты; реклама.

## 3. Автоматический контроль качества (не проверять руками)
CI (.github/workflows/ci.yml) на каждый push/PR:
1. secret-scan по коду (*.lua/*.py/*.yml) — падение при находке секрета;
2. структура веток (все обязательные файлы);
3. lua block-balance (tools/lua_check.py) на игровых ветках.
Где смотреть: вкладка Actions / галочка на PR. Красный CI = агент чинит в том же спринте (см. D21: фикс self-match сканера).

## 4. Быстрый контроль владельца (2 минуты)
```
sh tools/sync.sh             # синк всех проектов-папок (каждая папка в G:\Mega\git — свой GitHub-репо): fetch + pull --ff-only, ТОЛЬКО на получение (push не делаем)
sh tools/projects.sh         # Обзор «Другие проекты»: ВСЕ папки исходной папки — и git-репо (ветка/статус/PR/CI), и просто папки; + сколько репо GitHub не склонировано
sh tools/sync.sh --clone-missing   # доклонировать все недостающие репо GitHub в папку (существующие папки не затираются), затем обычный синк; --owner ORG — репо организации
sh tools/check.sh            # deep-мониторинг каждого репо: ветки, PR, CI, failed, lua QA по src/
DRM_ROOT=/other/folder sh tools/sync.sh   # другая исходная папка (сейчас: G:\Mega\git)
```
или вручную: Actions tab (CI) + `gh pr list --repo dreamkinRU/-drm-ROBLOX-games`.

## 5. Мониторинг от агента (каждый пинг владельца)
ветки → PR → CI runs (conclusion) → lua_check по всем веткам → отчёт + спринт. Красный CI/пропавшие файлы чинятся до зелёного.

## 6. Процесс работы над игрой
ветка игры → коммиты (QA зелёный) → push → CI зелёный → PR #N → (ревью) → ручная публикация по чек-листу в PR/README: скрипты → объекты мира → ID из Creator Dashboard → Play Solo → Publish → иконка/превью → органика.

## 7. Метрики продукта (Creator Hub)
D1 ≥ 30–40%, D7 ≥ 20%, конверсия в покупку 2–5%, Earned Robux; веха DevEx: 30 000+ Earned Robux → Cash Out (~$114–162) раз в месяц.

## 8. Бюджет
$100/игра = бюджет на разработку (ассеты/фриланс/инструменты) по BUDGET.md; резерв $2 неприкосновенен; реклама включается после первых метрик D1; агент денег не тратит.

## 9. Коммуникация
Любой пинг = цикл monitor + dispatch (спринт коммитов). Все решения фиксируются в docs/DECISIONS.md, статусы — в BOARD.md.

## 10. Безопасность (не обсуждается)
Секреты — только у владельца локально; автопаблиш — ручной чек-лист или Open Cloud на своём ПК (docs/AUTOPUBLISH.md); compliance 152-ФЗ/436-ФЗ/ToS — в docs/COMPLIANCE.md каждой ветки.
