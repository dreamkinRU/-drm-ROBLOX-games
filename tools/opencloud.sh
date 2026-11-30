#!/bin/sh
# opencloud.sh — Roblox Open Cloud API. Ключ ТОЛЬКО в env ROBLOX_CLOUD_KEY (никогда в репо, CI сканирует *.lua/*.py/*.yml).
# Universe ID игры после публикации: env ROBLOX_UNIVERSE_MAP="g01=123456789;g02=987654321" (Creator Dashboard → Game Settings).
# Использование:
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh frenzy <slug> [dur_sec]   — ServerFrenzy на всех серверах игры (topic drm/events)
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh lb <slug> [n]              — топ-n лидерборда OrderedDataStore LB_<slug>
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh stats <slug>               — ключ meta из DataStore Game_<slug> (joins/peak/coins_online/ts), пишет игра сама
#   ROBLOX_CLOUD_KEY=... sh tools/opencloud.sh backup <slug> [dir]        — бэкап LB_<slug> + meta в JSON (dir по умолчанию ~/drm-backups)
KEY=${ROBLOX_CLOUD_KEY:-}
cmd=$1; slug=$2
case "$cmd" in frenzy|lb|stats|backup) ;; *) echo "использование: opencloud.sh frenzy|lb <slug> [n]" >&2; exit 2;; esac
if [ -z "$KEY" ]; then echo "нет ROBLOX_CLOUD_KEY в env — положи ключ туда (не в репо)" >&2; exit 0; fi
command -v curl >/dev/null 2>&1 || { echo "нет curl" >&2; exit 0; }
uid=$(printf '%s' "${ROBLOX_UNIVERSE_MAP:-}" | tr ';' '\n' | grep "^$slug=" | cut -d= -f2)
if [ -z "$uid" ]; then echo "нет universe id для '$slug' в ROBLOX_UNIVERSE_MAP" >&2; exit 0; fi
case "$cmd" in
  frenzy)
    dur=${3:-60}
    curl -s -X POST "https://apis.roblox.com/messaging-service/v1/universes/$uid/topics/drm%2Fevents" \
      -H "x-api-key: $KEY" -H "Content-Type: application/json" \
      -d "{\"type\":\"frenzy\",\"dur\":$dur}" >/dev/null \
      && echo "frenzy отправлен: $slug (universe $uid, ${dur}s) — все серверы получат topic drm/events"
    ;;
  stats)
    curl -s "https://apis.roblox.com/datastores/v1/universes/$uid/standard-datastores/datastore/entries/entry?datastoreName=Game_$slug&entryKey=meta"       -H "x-api-key: $KEY" | python3 -c 'import sys,json
try: d=json.load(sys.stdin)
except Exception: exit(0)
v=d.get("value") if isinstance(d,dict) else d
if isinstance(v,dict): print("joins="+str(v.get("joins",0)), "peak="+str(v.get("peak",0)), "coins_online="+str(v.get("coins_online",0)), "ts="+str(v.get("ts",0)))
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
