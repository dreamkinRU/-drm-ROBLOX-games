#!/bin/sh
# universe.sh <slug> <universeId> [placeId] — дописывает export в ~/.drm_env (Git Bash: source ~/.drm_env)
# После первого ручного Publish в Studio: ID видны в Creator Dashboard → Game Settings.
slug=$1; uid=$2; pid=$3
[ -n "$slug" ] && [ -n "$uid" ] || { echo "использование: universe.sh g01 123456789 [placeId]" >&2; exit 2; }
{
  echo "export ROBLOX_UNIVERSE_MAP=\"${ROBLOX_UNIVERSE_MAP:+$ROBLOX_UNIVERSE_MAP;}$slug=$uid\""
  [ -n "$pid" ] && echo "export ROBLOX_PLACE_MAP=\"${ROBLOX_PLACE_MAP:+$ROBLOX_PLACE_MAP;}$slug=$pid\""
} >> "$HOME/.drm_env"
echo "записано в ~/.drm_env: $slug=$uid${pid:+ place=$pid} — выполни: source ~/.drm_env"
