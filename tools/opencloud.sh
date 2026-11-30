#!/bin/sh
# opencloud.sh — Roblox Open Cloud API. Ключ ТОЛЬКО в env ROBLOX_CLOUD_KEY (никогда в репо, CI сканирует *.lua/*.py/*.yml).
# Universe ID игры после публикации: env ROBLOX_UNIVERSE_MAP="g01=123456789;g02=987654321" (Creator Dashboard → Game Settings).
# Place ID: env ROBLOX_PLACE_MAP="g01=111222333" (URL place / Creator Dashboard). Помощники: tools/setenv-universe.bat, tools/universe.sh.
# Использование:
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh frenzy <slug> [dur_sec]   — ServerFrenzy на всех серверах игры (topic drm/events)
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh lb <slug> [n]              — топ-n лидерборда OrderedDataStore LB_<slug>
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh stats <slug>               — ключ meta из DataStore Game_<slug> (joins/peak/coins_online/ts/ab_buys/flags), пишет игра сама
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh backup <slug> [dir]        — бэкап LB_<slug> + meta в JSON (dir по умолчанию ~/drm-backups; ротация: последние ${DRM_BACKUP_KEEP:-30} файлов на игру)
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh notice <slug> "текст"     — объявление всем игрокам на всех серверах (type=notice)
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh config <slug> '{"frenzyMult":10,"shopMult":1.2}' — конфиг в рантайм (type=config)
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh publish <slug>             — публикация апдейта place: нужен place-<slug>.rbxl в корне ветки игры + ROBLOX_PLACE_MAP + у ключа скоуп на place publish
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh ver <slug>                 — последние версии плейса (name/versionType) из ROBLOX_PLACE_MAP
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh publish <slug>             — per-game апдейт (уже есть); unpublish <slug> — снять игру с публикации (Published-версия → Saved)
KEY=${ROBLOX_CLOUD_KEY:-}
cmd=$1; slug=$2
case "$cmd" in frenzy|lb|stats|backup|notice|config|publish|unpublish|ver) ;; *) echo "использование: opencloud.sh frenzy|notice|config|lb|stats|backup|publish|unpublish|ver <slug> [...]" >&2; exit 2;; esac
if [ -z "$KEY" ]; then echo "нет ROBLOX_CLOUD_KEY в env — положи ключ туда (не в репо)" >&2; exit 0; fi
command -v curl >/dev/null 2>&1 || { echo "нет curl" >&2; exit 0; }
uid=$(printf '%s' "${ROBLOX_UNIVERSE_MAP:-}" | tr ';' '\n' | grep "^$slug=" | cut -d= -f2)
if [ -z "$uid" ]; then echo "нет universe id для '$slug' в ROBLOX_UNIVERSE_MAP" >&2; exit 0; fi
case "$cmd" in
  frenzy|notice|config)
    if [ "$cmd" = "frenzy" ]; then
      body="{\"type\":\"frenzy\",\"dur\":${3:-60}}"
    elif [ "$cmd" = "notice" ]; then
      body=$(printf '%s' "$3" | python3 -c 'import sys,json; print(json.dumps({"type":"notice","text":sys.stdin.read().strip()}))')
    else
      body=$(printf '%s' "$3" | python3 -c 'import sys,json; d=json.loads(sys.stdin.read()); d["type"]="config"; print(json.dumps(d))')
    fi
    curl -s -X POST "https://apis.roblox.com/messaging-service/v1/universes/$uid/topics/drm%2Fevents" \
      -H "x-api-key: $KEY" -H "Content-Type: application/json" \
      -d "$body" >/dev/null \
      && echo "$cmd отправлен: $slug (universe $uid)"
    ;;
  publish)
    pid=$(printf '%s' "${ROBLOX_PLACE_MAP:-}" | tr ';' '\n' | grep "^$slug=" | cut -d= -f2)
    if [ -z "$pid" ]; then echo "нет place id для '$slug' в ROBLOX_PLACE_MAP (tools\\setenv-universe.bat $slug <universeId> <placeId>)" >&2; exit 0; fi
    f="place-$slug.rbxl"
    if [ ! -f "$f" ]; then echo "нет $f — сохрани place из Studio (File → Save As → .rbxl) в корень ветки игры" >&2; exit 0; fi
    v=$(curl -s -X POST "https://apis.roblox.com/cloud/v2/universes/$uid/places/$pid/versions" -H "x-api-key: $KEY" -F "file=@$f" | python3 -c 'import sys,json
try: print(json.load(sys.stdin).get("name",""))
except Exception: print("")' 2>/dev/null)
    if [ -z "$v" ]; then echo "upload FAIL — проверь скоуп ключа (place publish) и ROBLOX_PLACE_MAP" >&2; exit 1; fi
    curl -s -X PATCH "https://apis.roblox.com/cloud/v2/$v" -H "x-api-key: $KEY" -H "Content-Type: application/json" -d '{"versionType":"Published"}' >/dev/null
    echo "опубликовано: $slug → $v (Published)"
    ;;
  stats)
    curl -s "https://apis.roblox.com/datastores/v1/universes/$uid/standard-datastores/datastore/entries/entry?datastoreName=Game_$slug&entryKey=meta" -H "x-api-key: $KEY" | python3 -c 'import sys,json
try: d=json.load(sys.stdin)
except Exception: exit(0)
v=d.get("value") if isinstance(d,dict) else d
if isinstance(v,dict): print(" ".join(f"{k}={v[k]}" for k in sorted(v) if isinstance(v[k],(int,float,str))))
else: print("meta:", v)' 2>/dev/null
    ;;
  backup)
    dir=${3:-"$HOME/drm-backups"}
    mkdir -p "$dir"
    f="$dir/${slug}-$(date +%Y%m%d-%H%M%S).json"
    {
      echo '{"lb":'
      curl -s "https://apis.roblox.com/datastores/v1/universes/$uid/orderedDataStores/LB_$slug/scopes/global/entries?max_page_size=100&order_by=desc" -H "x-api-key: $KEY"
      echo ', "meta":'
      curl -s "https://apis.roblox.com/datastores/v1/universes/$uid/standard-datastores/datastore/entries/entry?datastoreName=Game_$slug&entryKey=meta" -H "x-api-key: $KEY"
      echo '}'
    } > "$f"
    echo "backup: $f"
    keep=${DRM_BACKUP_KEEP:-30}
    ls -1t "$dir/${slug}-"*.json 2>/dev/null | tail -n +"$((keep + 1))" | while IFS= read -r old; do rm -f "$old"; done
    ;;
  ver)
    pid=$(printf '%s' "${ROBLOX_PLACE_MAP:-}" | tr ';' '\n' | grep "^$slug=" | cut -d= -f2)
    if [ -z "$pid" ]; then echo "no place id for slug in ROBLOX_PLACE_MAP (setenv-universe.bat)" >&2; exit 0; fi
    curl -s "https://apis.roblox.com/cloud/v2/universes/$uid/places/$pid/versions?max_page_size=5" -H "x-api-key: $KEY" | python3 -c 'import sys,json
try: d=json.load(sys.stdin)
except Exception: exit(0)
for v in d.get("placeVersions",[]): print(v.get("name","?"), v.get("versionType","?"), v.get("createTime",""))' 2>/dev/null
    ;;
  unpublish)
    pid=$(printf '%s' "${ROBLOX_PLACE_MAP:-}" | tr ';' '\n' | grep "^$slug=" | cut -d= -f2)
    if [ -z "$pid" ]; then echo "no place id for slug in ROBLOX_PLACE_MAP (setenv-universe.bat)" >&2; exit 0; fi
    v=$(curl -s "https://apis.roblox.com/cloud/v2/universes/$uid/places/$pid/versions?max_page_size=100" -H "x-api-key: $KEY" | python3 -c 'import sys,json
try: d=json.load(sys.stdin)
except Exception: exit(0)
for x in d.get("placeVersions",[]):
    if x.get("versionType")=="Published": print(x.get("name","")); break' 2>/dev/null)
    if [ -z "$v" ]; then echo "$slug: нет Published-версии — уже снято с публикации или не публиковалось" >&2; exit 0; fi
    curl -s -X PATCH "https://apis.roblox.com/cloud/v2/$v" -H "x-api-key: $KEY" -H "Content-Type: application/json" -d '{"versionType":"Saved"}' >/dev/null
    echo "снято с публикации: $slug ($v → Saved; страница игры станет приватной)"
    ;;
  lb)
    n=${3:-10}
    curl -s "https://apis.roblox.com/datastores/v1/universes/$uid/orderedDataStores/LB_$slug/scopes/global/entries?max_page_size=$n&order_by=desc" \
      -H "x-api-key: $KEY" | python3 -c 'import sys,json
try: d=json.load(sys.stdin)
except Exception: exit(0)
for i,e in enumerate(d.get("entries",[])): print(i+1, e.get("key"), e.get("value"))' 2>/dev/null
    ;;
esac
