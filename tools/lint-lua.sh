#!/bin/sh
# lint-lua.sh src/*.lua — эвристический анти-эксплойт линтер (в CI поверх block-balance).
# FAIL: getfenv/setfenv/loadstring.
# WARN: OnServerEvent/OnServerInvoke обработчик без единой валидации аргументов в первых 14 строках.
# exit 1 при наличии FAIL.
fail=0
for f in "$@"; do
  [ -f "$f" ] || continue
  if [ "$(basename "$f")" = "Admin.lua" ] && ! grep -q 'ADMINS\[game.CreatorId\]' "$f"; then
    echo "FAIL  $f: админка без владельца (нужно ADMINS[game.CreatorId] = true)"; fail=1
  fi
  if grep -qE 'getfenv|setfenv|loadstring' "$f"; then
    grep -nE 'getfenv|setfenv|loadstring' "$f" | sed "s|^|FAIL  $f:|"
    fail=1
  fi
  awk -v F="$f" '
    /OnServerInvoke|OnServerEvent/ {
      h = NR; ok = 0
      for (i = 0; i < 14; i++) {
        if ((getline line) > 0) { if (line ~ /pcall|tonumber|typeof|string\.match|math\.clamp|tostring/) ok = 1 }
        else break
      }
      if (!ok) print "WARN  " F ":" h ": обработчик без валидации аргументов"
    }
  ' "$f"
done
if [ $fail -eq 0 ]; then echo "lint: ok"; else echo "lint: FAIL"; fi
exit $fail
