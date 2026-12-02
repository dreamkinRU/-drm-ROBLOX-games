# ghapi.sh — доступ к GitHub API без обязательного GitHub CLI.
# Приоритет: gh (если авторизован). Иначе curl — публичный репо, без токена (лимит 60 запросов/ч, кэш 300с).
# Подключать после REPO="owner/repo":  . "$(dirname "$0")/ghapi.sh"   (или . "$SELF/tools/ghapi.sh")
GH_SRC="none"
command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1 && GH_SRC="gh"
if [ "$GH_SRC" != "gh" ] && command -v curl >/dev/null 2>&1; then GH_SRC="curl"; fi
GH_OK=0; [ "$GH_SRC" != "none" ] && GH_OK=1
DRM_CACHE=${DRM_CACHE:-${TMPDIR:-/tmp}/drm-api-cache}
# PAT-кандидаты: env DRM_GH_TOKEN, затем ~/.ghrules.txt. При 401 (отозванный токен) api() пробует следующего.
# Токен идёт только в память (Authorization header), никогда не печатается и не коммитится.
GH_TOKENS=""
[ -n "${DRM_GH_TOKEN:-}" ] && GH_TOKENS="$DRM_GH_TOKEN"
for tf in "$HOME/.ghrules.txt" "$USERPROFILE/.ghrules.txt"; do
  if [ -f "$tf" ]; then ft=$(tr -d '\r\n \t' < "$tf"); [ -n "$ft" ] && GH_TOKENS="$GH_TOKENS $ft"; break; fi
done
gh_tok_n() { printf '%s\n' $GH_TOKENS | sed -n "$1p"; }
api() {
  if [ "$GH_SRC" = "gh" ]; then gh api "repos/$REPO/$1" 2>/dev/null; return; fi
  [ "$GH_SRC" != "curl" ] && return 0
  case "$1" in
    root/*) url="https://api.github.com/${1#root/}" ;;
    *) url="https://api.github.com/repos/$REPO/$1" ;;
  esac
  tmp=$(mktemp 2>/dev/null || echo /tmp/drm-api-body.$$)
  try_curl() {
    t=$1
    if [ -n "$t" ]; then
      curl -s --connect-timeout 3 --max-time 10 -o "$tmp" -w '%{http_code}' -H "Authorization: Bearer $t" -H "User-Agent: drmRobloxStudio-studio-panel" -H "Accept: application/vnd.github+json" "$url" 2>/dev/null
    else
      curl -s --connect-timeout 3 --max-time 10 -o "$tmp" -w '%{http_code}' -H "User-Agent: drmRobloxStudio-studio-panel" -H "Accept: application/vnd.github+json" "$url" 2>/dev/null
    fi
  }
  t1=$(gh_tok_n 1)
  code=$(try_curl "$t1")
  if [ "$code" = "401" ]; then
    t2=$(gh_tok_n 2)
    if [ -n "$t2" ] && [ "$t2" != "$t1" ]; then
      echo "api $1 → HTTP 401, пробую PAT из файла (старый, видимо, отозван перевыпуском)" >&2
      code=$(try_curl "$t2")
    fi
  fi
  [ -z "$code" ] && code=000
  if [ "$code" = "200" ]; then
    cat "$tmp"
  else
    case "$code" in
      401) echo "api $1 → HTTP 401 (все PAT невалидны/отозваны — перевыпусти и обнови ~/.ghrules.txt или env; или работаем через gh-pages)" >&2 ;;
      403) echo "api $1 → HTTP 403 (rate limit; нужен валидный PAT)" >&2 ;;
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

apip() {
  # apip <endpoint> <METHOD> <json-body> — mutating API (merge PR и т.п.).
  # gh: --method + --input; curl: -X + -d с PAT-кандидатами (401 → следующий). Токен только в памяти.
  ep=$1; m=$2; body=$3
  if [ "$GH_SRC" = "gh" ]; then printf '%s' "$body" | gh api --method "$m" "repos/$REPO/$ep" --input - 2>/dev/null; return; fi
  [ "$GH_SRC" != "curl" ] && return 1
  case "$ep" in
    root/*) url="https://api.github.com/${ep#root/}" ;;
    *) url="https://api.github.com/repos/$REPO/$ep" ;;
  esac
  tmp=$(mktemp 2>/dev/null || echo /tmp/drm-api-body.$$)
  try_put() {
    t=$1
    if [ -n "$t" ]; then
      curl -s --connect-timeout 3 --max-time 15 -X "$m" -o "$tmp" -w '%{http_code}' -H "Authorization: Bearer $t" -H "User-Agent: drmRobloxStudio-studio-panel" -H "Accept: application/vnd.github+json" -H "Content-Type: application/json" -d "$body" "$url" 2>/dev/null
    else
      curl -s --connect-timeout 3 --max-time 15 -X "$m" -o "$tmp" -w '%{http_code}' -H "User-Agent: drmRobloxStudio-studio-panel" -H "Accept: application/vnd.github+json" -H "Content-Type: application/json" -d "$body" "$url" 2>/dev/null
    fi
  }
  t1=$(gh_tok_n 1)
  code=$(try_put "$t1")
  if [ "$code" = "401" ]; then
    t2=$(gh_tok_n 2)
    if [ -n "$t2" ] && [ "$t2" != "$t1" ]; then code=$(try_put "$t2"); fi
  fi
  [ -z "$code" ] && code=000
  if [ "$code" = "200" ] || [ "$code" = "201" ]; then cat "$tmp"; else echo "apip $ep → HTTP $code" >&2; fi
  rm -f "$tmp"
}
