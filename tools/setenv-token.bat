chcp 65001 >nul
setlocal
REM setenv-token.bat — сохраняет GitHub PAT (read-only) в DRM_GH_TOKEN (user env).
REM Зачем: в curl-режиме без токена лимит api.github.com = 60 запросов/ч (панель может показать PR/CI пустыми).
REM С PAT (5000/ч) панель работает полностью без установки GitHub CLI.
REM Токен создай: github.com → Settings → Developer settings → Personal access tokens (fine-grained)
REM   → Repository access: Only select / All public → Permissions: Metadata Read, Pull requests Read, Contents Read, Actions Read, Issues Read.
REM Токен живёт только в env машины, никогда не попадает в репо.
set /p TOK=Вставь PAT и нажми Enter:
if not defined TOK (echo Отмена & exit /b 2)
setx DRM_GH_TOKEN "%TOK%" >nul && echo OK: DRM_GH_TOKEN сохранён в user env. Открой НОВОЕ окно терминала и проверь: echo %%DRM_GH_TOKEN%%
endlocal
exit /b 0
