# ghapi.sh — доступ к GitHub API без обязательного GitHub CLI.
# Приоритет: gh (если авторизован). Иначе curl — публичный репо, без токена (лимит 60 запросов/ч, кэш 300с).
# Подключать после REPO="owner/repo":  . "$(dirname "$0")/ghapi.sh"   (или . "$SELF/tools/ghapi.sh")
GH_SRC="none"
command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1 && GH_SRC="gh"
if [ "$GH_SRC" != "gh" ] && command -v curl >/dev/null 2>&1; then GH_SRC="curl"; fi
GH_OK=0; [ "$GH_SRC" != "none" ] && GH_OK=1
DRM_CACHE=${DRM_CACHE:-${TMPDIR:-/tmp}/drm-api-cache}
# PAT: env DRM_GH_TOKEN или файл ~/.ghrules.txt (токен оттуда только в память, никогда не печатается и не коммитится)
if [ -z "${DRM_GH_TOKEN:-}" ]; then
  for tf in "$HOME/.ghrules.txt" "$USERPROFILE/.ghrules.txt"; do
    if [ -f "$tf" ]; then DRM_GH_TOKEN=$(tr -d '\r\n \t' < "$tf"); break; fi
  done
fi
api() {
  if [ "$GH_SRC" = "gh" ]; then gh api "repos/$REPO/$1" 2>/dev/null; return; fi
  [ "$GH_SRC" != "curl" ] && return 0
  case "$1" in
    root/*) url="https://api.github.com/${1#root/}" ;;
    *) url="https://api.github.com/repos/$REPO/$1" ;;
  esac
  tmp=$(mktemp 2>/dev/null || echo /tmp/drm-api-body.$$)
  if [ -n "${DRM_GH_TOKEN:-}" ]; then
    code=$(curl -s --connect-timeout 3 --max-time 10 -o "$tmp" -w '%{http_code}' -H "Authorization: Bearer $DRM_GH_TOKEN" -H "User-Agent: drmAIcu-studio-panel" -H "Accept: application/vnd.github+json" "$url" 2>/dev/null)
  else
    code=$(curl -s --connect-timeout 3 --max-time 10 -o "$tmp" -w '%{http_code}' -H "User-Agent: drmAIcu-studio-panel" -H "Accept: application/vnd.github+json" "$url" 2>/dev/null)
  fi
  [ -z "$code" ] && code=000
  if [ "$code" = "200" ]; then
    cat "$tmp"
  else
    case "$code" in
      401) echo "api $1 → HTTP 401 (PAT невалидный/отозван перевыпуском — после setenv-token.bat открой НОВОЕ окно терминала)" >&2 ;;
      403) echo "api $1 → HTTP 403 (rate limit; нужен валидный PAT: tools/setenv-token.bat)" >&2 ;;
      *) echo "api $1 → HTTP $code" >&2 ;;
    esac
  fi
  rm -f "$tmp"
}
apic() {
  if [ "$GH_SRC" != "curl" ]; then api "$1"; return; fi
  key=$(printf '%s' "$1" | md5sum | cut -d' ' -f1)
  cf="$DRM_CACHE/$key.json"
  if [ -f "$cf" ]; then
    now=$(date +%s); mt=$(stat -c %Y "$cf" 2>/dev/null || echo 0)
    if [ $((now - mt)) -lt 600 ]; then cat "$cf"; return; fi
  fi
  echo "→ api $1" >&2
  out=$(api "$1")
  if [ -n "$out" ]; then mkdir -p "$DRM_CACHE" 2>/dev/null; printf '%s' "$out" > "$cf" 2>/dev/null; fi
  printf '%s' "$out"
}
py() {
  c=$1; shift
  if command -v python3 >/dev/null 2>&1; then python3 -c "$c" "$@" 2>/dev/null
  elif command -v python >/dev/null 2>&1; then python -c "$c" "$@" 2>/dev/null
  fi
}
