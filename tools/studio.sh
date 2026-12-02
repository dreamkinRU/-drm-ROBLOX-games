#!/bin/sh
# studio.sh — панель управления играми (SaaS-стиль, светлая/тёмная тема).
# Генерирует один самодостаточный HTML-файл: карточки игр g01–g10 (ветка, PR, CI, синк),
# KPI, чек-лист ручных шагов + пошаговые инструкции (подробнее — docs/STEPS.md). Данные: gh (ветки/PR/CI) + локальный git в DRM_ROOT.
# Использование: sh tools/studio.sh [--watch N] [out.html]
#   --watch N — перегенерировать панель каждые N секунд (по умолчанию 60); по умолчанию studio.html в текущей папке
WATCH=0
while [ $# -gt 0 ]; do
  case "$1" in
    --watch) WATCH=${2:-60}; shift 2 ;;
    *) OUT=$1; shift ;;
  esac
done
OUT=${OUT:-studio.html}
REPO="dreamkinRU/-drm-ROBLOX-games"
P0_LIST="g01-star-forge g10-lucky-chests g03-egg-hatch"  # приоритет публикации (P0) — эти карточки сверху
ROOT=${DRM_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}
ROOT=$(printf '%s' "$ROOT" | tr '\\' '/')
VER=$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null)
[ -n "$VER" ] || VER=$(git rev-parse --short HEAD 2>/dev/null)
[ -n "$VER" ] || VER="local"
RVER=$(git -C "$ROOT" rev-parse --short origin/main 2>/dev/null); [ -n "$RVER" ] || RVER="?"
STAMP=$(date '+%Y-%m-%d %H:%M:%S')
. "$(dirname "$0")/ghapi.sh"
T0=$(date +%s)

# имя|жанр по ветке vibe/gXX-...-adb8c0
GAMES="g01-star-forge|Звёздная кузня|кликер
g02-lava-obby|Лавовый подъём|обби
g03-egg-hatch|Яйцеклад|симулятор яиц
g04-factory|Фабрика звёзд|тайкун
g05-tower-defense|Башни звёздного фронта|tower defense
g06-pizza-sim|Пиццерия|симулятор заказов
g07-prison-escape|Побег из Серой башни|escape
g08-arena-pvp|Арена|PvP
g09-race|Неоновый гран-при|гонки
g10-lucky-chests|Сундуки удачи|казуал"

lsremote=$(git -C "$ROOT" -c http.lowSpeedLimit=1 -c http.lowSpeedTime=8 ls-remote --heads origin 'vibe/g*' 2>/dev/null)
branches=$(printf '%s\n' "$lsremote" | awk '{print $2}' | sed 's|refs/heads/||' | sort)
[ -n "$branches" ] || branches=$(apic 'branches?per_page=100' | py 'import sys,json
for b in json.load(sys.stdin): print(b["name"])' | grep '^vibe/g' | sort)
gdates=""; gdtime=""; gdfresh=0
gd=$(git -C "$ROOT" show "refs/remotes/origin/gh-pages:panel-data.json" 2>/dev/null)
gdt=$(git -C "$ROOT" show "refs/remotes/origin/gh-pages:panel-data.tsv" 2>/dev/null)
if [ -z "$gd" ] && [ -z "$gdt" ]; then
  git -C "$ROOT" -c http.lowSpeedLimit=1 -c http.lowSpeedTime=8 fetch -q origin gh-pages:refs/remotes/origin/gh-pages 2>/dev/null || echo "gh-pages fetch (refspec) не удался — пробую FETCH_HEAD" >&2
  gd=$(git -C "$ROOT" show "refs/remotes/origin/gh-pages:panel-data.json" 2>/dev/null)
  gdt=$(git -C "$ROOT" show "refs/remotes/origin/gh-pages:panel-data.tsv" 2>/dev/null)
  if [ -z "$gd" ] && [ -z "$gdt" ]; then
    git -C "$ROOT" -c http.lowSpeedLimit=1 -c http.lowSpeedTime=8 fetch -q origin gh-pages 2>/dev/null || echo "gh-pages fetch (FETCH_HEAD) тоже не удался — git-сеть до github.com не ходит; работаем по API/PAT" >&2
    gd=$(git -C "$ROOT" show "FETCH_HEAD:panel-data.json" 2>/dev/null)
    gdt=$(git -C "$ROOT" show "FETCH_HEAD:panel-data.tsv" 2>/dev/null)
  fi
  [ -n "$gd$gdt" ] && echo "gh-pages panel-data подтянут через git fetch (API не нужен)"
fi
if [ -n "$gdt" ]; then
  gdtime=$(printf '%s\n' "$gdt" | awk -F'\t' '$1=="meta"{print $3; exit}')
  gde=$(date -d "$gdtime" +%s 2>/dev/null)
  if [ -n "$gde" ] && [ $(( $(date +%s) - gde )) -lt 86400 ]; then gdfresh=1; fi
  gdates=$(printf '%s\n' "$gdt" | awk -F'\t' '$1=="branch"{print $2 "\t" substr($4,1,10)}')
elif [ -n "$gd" ]; then
  gdates=$(printf '%s' "$gd" | py 'import sys,json
try:
    for b in json.load(sys.stdin).get("branches", []): print(b["name"] + "\t" + (b.get("date") or "")[:10])
except Exception: pass')
fi
NET_OK=0
[ -n "$lsremote" ] && NET_OK=1
[ -z "$lsremote" ] && [ -n "$branches" ] && NET_OK=1
[ -n "$gd$gdt" ] && NET_OK=1
for b in $branches; do
  slug=${b#vibe/}; slug=${slug%-adb8c0}
  case "$GAMES" in *"$slug|"*) continue ;; esac
  GAMES="$GAMES
$slug|$slug|игра"
done
if [ "$gdfresh" = "1" ] && [ -n "$gdt" ]; then
  prs=$(printf '%s\n' "$gdt" | awk -F'\t' '$1=="pr"{print $2 "\t" $3 "\t" $4}')
  runs=$(printf '%s\n' "$gdt" | awk -F'\t' '$1=="run"{print $2 "\t" $3 "\t" $4}')
  echo "PR/CI из gh-pages panel-data.tsv (сборка $gdtime) — API пропущен, панель из git"
else
  prs=$(apic 'pulls?state=open&per_page=100' | py 'import sys,json
for p in json.load(sys.stdin): print(p["head"]["ref"] + "\t" + str(p["number"]) + "\t" + p["title"])')
  runs=$(apic 'actions/runs?per_page=100' | py 'import sys,json
for w in json.load(sys.stdin).get("workflow_runs", []): print(w["head_branch"] + "\t" + str(w["conclusion"]) + "\t" + w["html_url"])')
  if [ -n "$gdt" ]; then
    [ -z "$branches" ] && branches=$(printf '%s\n' "$gdt" | awk -F'\t' '$1=="branch"{print $2}' | grep '^vibe/g' | sort)
    [ -z "$prs" ] && prs=$(printf '%s\n' "$gdt" | awk -F'\t' '$1=="pr"{print $2 "\t" $3 "\t" $4}')
    [ -z "$runs" ] && runs=$(printf '%s\n' "$gdt" | awk -F'\t' '$1=="run"{print $2 "\t" $3 "\t" $4}')
  elif [ -n "$gd" ]; then
    [ -z "$branches" ] && branches=$(printf '%s' "$gd" | py 'import sys,json
try:
    for b in json.load(sys.stdin).get("branches", []): print(b["name"])
except Exception: pass' | grep '^vibe/g' | sort)
    [ -z "$prs" ] && prs=$(printf '%s' "$gd" | py 'import sys,json
try:
    for p in json.load(sys.stdin).get("prs", []): print(p["head"] + "\t" + str(p["number"]) + "\t" + p["title"])
except Exception: pass')
    [ -z "$runs" ] && runs=$(printf '%s' "$gd" | py 'import sys,json
try:
    for w in json.load(sys.stdin).get("runs", []): print(w["branch"] + "\t" + str(w.get("conclusion")) + "\t" + w.get("url", ""))
except Exception: pass')
  fi
fi

echo "API: $GH_SRC · кэш: $DRM_CACHE"
GH_NOTE=""
if [ "$GH_OK" = "0" ]; then GH_NOTE="нет доступа к GitHub API (ни gh, ни curl) — PR/CI пустые"; fi
if ! command -v python3 >/dev/null 2>&1 && ! command -v python >/dev/null 2>&1; then GH_NOTE="${GH_NOTE:+$GH_NOTE · }нет python в PATH — установи Python 3 (python.org, галка Add to PATH); TSV-данные gh-pages работают и без него"; fi
if [ -z "$branches" ]; then
  branches=$(git -C "$ROOT" for-each-ref --format='%(refname:short)' 'refs/remotes/origin/vibe/g*' 2>/dev/null | sed 's|^origin/||' | sort)
  [ -n "$branches" ] || branches=$(git -C "$ROOT" for-each-ref --format='%(refname:short)' 'refs/heads/vibe/g*' 2>/dev/null | sort)
  if [ -n "$branches" ]; then GH_NOTE="${GH_NOTE:+$GH_NOTE · }ветки взяты из локального git"; fi
fi
BANNER=""
if [ -n "$GH_NOTE" ]; then BANNER="<div style=\"background:#dc2626;color:#fff;padding:8px 24px;font-size:13px\">⚠ $GH_NOTE · API: $GH_SRC</div>"; fi
if [ "$GH_SRC" = "curl" ] && [ "$gdfresh" != "1" ]; then
  rl=$(apic 'root/rate_limit' | py 'import sys,json
try: r=json.load(sys.stdin)["resources"]["core"]; print(str(r["remaining"]) + "/" + str(r["limit"]))
except Exception: print("?")')
  rl=${rl:-?}
  echo "rate limit (core): $rl · токен DRM_GH_TOKEN: ${DRM_GH_TOKEN:+задан}"
  if [ -z "$runs" ] || [ -z "$prs" ]; then
    GH_NOTE="${GH_NOTE:+$GH_NOTE · }curl: PR/CI пустые — HTTP-коды выше (403 = rate limit, 401 = PAT невалидный, 000 = api.github.com недоступен). Либо PAT: tools\setenv-token.bat; либо данные из gh-pages: проверь, что start.bat стянул ветку gh-pages (fetch +refs/heads/*)"
    BANNER="<div style=\"background:#dc2626;color:#fff;padding:8px 24px;font-size:13px\">⚠ $GH_NOTE · API: $GH_SRC</div>"
  elif [ -n "$gdt" ] || [ -n "$gd" ]; then
    echo "PR/CI/даты взяты из gh-pages panel-data (сборка ${gdtime:-?}, обновляется nightly 03:00 UTC) — API не нужен"
  fi
fi

ci_of() { printf '%s\n' "$runs" | awk -F'\t' -v b="vibe/$1-adb8c0" '$1==b{print $2; exit}'; }
ciu_of() { printf '%s\n' "$runs" | awk -F'\t' -v b="vibe/$1-adb8c0" '$1==b{print $3; exit}'; }
sha_of() {
  sha=$(printf '%s\n' "$lsremote" | awk -v b="refs/heads/vibe/$1-adb8c0" '$2==b{print $1; exit}')
  [ -n "$sha" ] || sha=$(git -C "$ROOT" rev-parse --verify "refs/remotes/origin/vibe/$1-adb8c0" 2>/dev/null)
  echo "$sha"
}
date_of() {
  sha=$(sha_of "$1")
  if [ -n "$sha" ]; then d=$(git -C "$ROOT" log -1 --format=%ci "$sha" 2>/dev/null | cut -c1-10); [ -n "$d" ] && { echo "$d"; return; }; fi
  d=$(printf '%s\n' "$gdates" | awk -F'\t' -v b="vibe/$1-adb8c0" '$1==b{print $2; exit}')
  [ -n "$d" ] && { echo "$d"; return; }
  [ "$NET_OK" = "1" ] && apic "branches/vibe/$1-adb8c0" | py 'import sys,json
try: print(json.load(sys.stdin)["commit"]["commit"]["committer"]["date"][:10])
except Exception: print("")'
}
pub_of() {
  if git -C "$ROOT" cat-file -e "refs/remotes/origin/vibe/$1-adb8c0:docs/PUBLISH.md" 2>/dev/null; then echo 1; return; fi
  sha=$(sha_of "$1")
  if [ -n "$sha" ] && git -C "$ROOT" cat-file -e "$sha:docs/PUBLISH.md" 2>/dev/null; then echo 1; return; fi
  [ "$NET_OK" = "1" ] && apic "contents/docs/PUBLISH.md?ref=vibe/$1-adb8c0" | py 'import sys,json
try: print("1" if json.load(sys.stdin).get("sha") else "")
except Exception: print("")'
}
pubmd_of() {
  if git -C "$ROOT" cat-file -e "refs/remotes/origin/vibe/$1-adb8c0:docs/PUBLISH.md" 2>/dev/null; then
    git -C "$ROOT" show "refs/remotes/origin/vibe/$1-adb8c0:docs/PUBLISH.md" 2>/dev/null; return
  fi
  sha=$(sha_of "$1")
  if [ -n "$sha" ] && git -C "$ROOT" cat-file -e "$sha:docs/PUBLISH.md" 2>/dev/null; then
    git -C "$ROOT" show "$sha:docs/PUBLISH.md" 2>/dev/null; return
  fi
  if [ "$NET_OK" = "1" ]; then
    apic "contents/docs/PUBLISH.md?ref=vibe/$1-adb8c0" | py 'import sys,json,base64
try: sys.stdout.write(base64.b64decode(json.load(sys.stdin)["content"]).decode("utf-8","replace"))
except Exception: pass'
  fi
}
md_of() {
  if git -C "$ROOT" cat-file -e "refs/remotes/origin/vibe/$1-adb8c0:$2" 2>/dev/null; then
    git -C "$ROOT" show "refs/remotes/origin/vibe/$1-adb8c0:$2" 2>/dev/null; return
  fi
  sha=$(sha_of "$1")
  if [ -n "$sha" ] && git -C "$ROOT" cat-file -e "$sha:$2" 2>/dev/null; then
    git -C "$ROOT" show "$sha:$2" 2>/dev/null; return
  fi
  if [ "$NET_OK" = "1" ]; then
    apic "contents/$2?ref=vibe/$1-adb8c0" | py 'import sys,json,base64
try: sys.stdout.write(base64.b64decode(json.load(sys.stdin)["content"]).decode("utf-8","replace"))
except Exception: pass'
  fi
}
md_html() {
  sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' | grep -v '^```' | head -n "$1" | sed ':a;N;$!ba;s/\n/<br>/g'
}
pr_of() { printf '%s\n' "$prs" | awk -F'\t' -v b="vibe/$1-adb8c0" '$1==b{print $2; exit}'; }
sync_of() {
  [ -d "$ROOT" ] || { echo "нет папки"; return; }
  d=""
  for cand in "$ROOT/$1" "$ROOT"/$1-* "$ROOT/-drm-ROBLOX-games"; do
    if [ -d "$cand/.git" ]; then d=$cand; break; fi
  done
  [ -n "$d" ] || { echo "ветка в этом репо"; return; }
  br="vibe/$1-adb8c0"
  if git -C "$d" show-ref --verify --quiet "refs/heads/$br" 2>/dev/null; then
    b=$br
  else
    b=$(git -C "$d" branch --show-current 2>/dev/null)
  fi
  if [ -z "$b" ]; then echo "detached"; return; fi
  if git -C "$d" show-ref --verify --quiet "refs/remotes/origin/$b" 2>/dev/null; then
    c=$(git -C "$d" rev-list --left-right --count "HEAD...origin/$b" 2>/dev/null | tr '\t' ' ')
    a=${c%% *}; bb=${c#* }
    if [ "$a" -gt 0 ] && [ "$bb" -gt 0 ]; then echo "расходится a=$a b=$bb"
    elif [ "$a" -gt 0 ]; then echo "впереди на $a"
    elif [ "$bb" -gt 0 ]; then echo "отстаёт на $bb"
    else echo "ок"; fi
  elif [ "$b" = "$br" ]; then echo "ветка только на remote";
  else echo "ветки нет на remote"; fi
}

n_games=0; n_pr=0; n_ci_ok=0; n_go=0; GO_LIST=""; n_ci_fail=0
ROWS=""
while IFS='|' read -r slug name genre; do
  [ -n "$slug" ] || continue
  br="vibe/$slug-adb8c0"
  case " $P0_LIST " in *" $slug "*) p0=1;; *) p0=0;; esac
  if printf '%s\n' "$branches" | grep -qx "$br"; then inrepo="да"; else inrepo="нет"; fi
  ci=$(ci_of "$slug"); [ -n "$ci" ] || ci="—"
  [ "$ci" = "failure" ] && n_ci_fail=$((n_ci_fail + 1))
  mready=""
  [ "$ci" = "success" ] && n_ci_ok=$((n_ci_ok + 1))
  pr=$(pr_of "$slug"); [ -n "$pr" ] || pr="—"
  [ "$pr" != "—" ] && n_pr=$((n_pr + 1))
  sy=$(sync_of "$slug")
  hint="готово к чек-листу публикации"
  if [ "$ci" = "failure" ]; then hint="CI красный — чини перед пушем"
  else
    gl=$(git -C "$ROOT" show "refs/remotes/origin/$br:src/Game.lua" 2>/dev/null)
    if [ -n "$gl" ]; then
      ids0=$(printf '%s\n' "$gl" | grep -cE 'PassId = 0|PROD_[A-Z]+ = 0')
    elif [ "$NET_OK" = "1" ]; then
      ids0=$(apic "contents/src/Game.lua?ref=$br" | py 'import sys,json,base64
try: sys.stdout.write(base64.b64decode(json.load(sys.stdin)["content"]).decode("utf-8","replace"))
except Exception: pass' | grep -cE 'PassId = 0|PROD_[A-Z]+ = 0')
    else
      ids0=""
    fi
    if [ "${ids0:-0}" -gt 0 ]; then hint="ID монетизации = 0 → заведи в Creator Dashboard"
    elif [ "$pr" != "—" ] && [ "$ci" = "success" ]; then
      mg=$(apic "pulls/$pr" | py 'import sys,json
try: print(str(json.load(sys.stdin).get("mergeable")).lower())
except Exception: print("")')
      if [ "$mg" = "true" ]; then hint="PR #$pr green+mergeable → merge (или auto-merge)"; mready="готов"; else hint="PR #$pr green → review/merge"; fi
    fi
  fi
  pubmd=$(pub_of "$slug")
  pubfull=$(pubmd_of "$slug")
  gdesc=$(md_of "$slug" README.md | md_html 25)
  gideas=$(md_of "$slug" docs/IDEAS.md | md_html 15)
  pubn=$(printf '%s\n' "$pubfull" | grep -c '^## [0-9]' || true)
  if [ "$ci" = "—" ]; then
    if [ -n "$pubmd" ]; then pub="GO?"; pubc="#d97706"; else pub="—"; pubc="#9ca3af"; fi
  elif [ "$ci" = "failure" ] || [ -z "$pubmd" ]; then pub="NO-GO"; pubc="#dc2626"
  else pub="GO"; pubc="#16a34a"; fi
  [ "$pub" = "GO" ] && { n_go=$((n_go + 1)); GO_LIST="$GO_LIST $slug"; }
  ld=$(date_of "$slug"); [ -n "$ld" ] || ld="—"
  if [ "$ci" = "failure" ]; then hp="CI красный"; hpc="#dc2626"
  elif [ "$pub" = "NO-GO" ]; then hp="публикация NO-GO"; hpc="#dc2626"
  elif [ "$pr" = "—" ]; then hp="нет PR"; hpc="#d97706"
  elif [ "$ci" = "success" ] && [ "$pub" = "GO" ]; then hp="ок"; hpc="#16a34a"
  else hp="—"; hpc="#9ca3af"; fi
  lb=""; st=""
  if [ -n "$ROBLOX_CLOUD_KEY" ] && [ -f tools/opencloud.sh ]; then
    lb=$(sh tools/opencloud.sh lb "$slug" 3 2>/dev/null | head -1 | awk '{print "топ: "$3" ("$2")"}')
    st=$(sh tools/opencloud.sh stats "$slug" 2>/dev/null | head -1)
  fi
  [ "$inrepo" = "да" ] && n_games=$((n_games + 1))
  cicolor="#9ca3af"; [ "$ci" = "success" ] && cicolor="#16a34a"; [ "$ci" = "failure" ] && cicolor="#dc2626"
  cc="card"; [ "$ci" = "failure" ] && cc="card alert"
  ciu=$(ciu_of "$slug"); if [ -n "$ciu" ]; then cil="<a href=\"$ciu\">$ci</a>"; else cil="$ci"; fi
  if [ "$pr" != "—" ]; then prl="<a href=\"https://github.com/$REPO/pull/$pr\" data-tip=\"ветка $br · в репо: $inrepo · коммит: $ld · PR #$pr\">#$pr</a>"; else prl="$pr"; fi
  ROWS="$ROWS
    <div class=\"$cc\" data-slug=\"$slug\" data-ci=\"$ci\" data-pub=\"$pub\" data-p0=\"$p0\" data-date=\"$ld\">
      <div class=\"card-top\"><span class=\"dot\" style=\"background:$cicolor;color:$cicolor\"></span><b class=\"gname\">$name</b><span class=\"genre\">$genre</span></div>
      <div class=\"row\"><span>статус: <b style=\"color:$hpc\">$hp</b></span><span>PR: <b>$prl</b></span><span>CI: <b style=\"color:$cicolor\">$cil</b></span><span>merge: <b>$mready</b></span><span>синк: $sy</span><span>публикация: <b style=\"color:$pubc\" data-tip=\"ручной Publish в Studio по docs/PUBLISH.md, Rojo Sync\">$pub</b></span></div>
      <div class=\"muted\">D1: — · D7: — · конверсия: — · Earned: —${lb:+ · LB $lb}${st:+ · мета $st} · <span class=\"pubck-info\" data-slug=\"$slug\" data-total=\"$pubn\">чек-лист: —</span></div>
      <div class=\"row\"><b>следующий шаг:</b> $hint</div>
      <div class=\"row\"><a class=\"btn\" href=\"https://github.com/$REPO/blob/$br/docs/PUBLISH.md\">Чек-лист публикации</a><a class=\"btn\" href=\"https://github.com/$REPO/tree/$br\">Ветка</a><a class=\"btn\" href=\"game-$slug.html\">Игра →</a><button class=\"btn pub-btn\" data-slug=\"$slug\" data-op=\"publish\">Опубликовать</button><button class=\"btn pub-btn\" data-slug=\"$slug\" data-op=\"unpublish\">Снять с публикации</button></div>
      <div class=\"gdata\" style=\"display:none\"><h3>$name <span class=\"muted\">$genre</span></h3><div class=\"row\"><span>ветка <code>$br</code></span><span>в репо: $inrepo</span><span>коммит: $ld</span><span>PR: $prl</span><span>CI: $cil</span><span>merge: $mready</span><span>публикация: $pub</span><span>синк: $sy</span></div><h4>Описание (README ветки)</h4><div class=\"muted\">$gdesc</div><h4>Идеи и особенности (docs/IDEAS.md)</h4><div class=\"muted\">$gideas</div><div class=\"row\"><a class=\"btn\" href=\"https://github.com/$REPO/tree/$br\">Ветка</a><a class=\"btn\" href=\"https://github.com/$REPO/blob/$br/docs/PUBLISH.md\">Чек-лист</a><a class=\"btn\" href=\"game-$slug.html\">Игра →</a></div></div>
    </div>"
done <<EOF
$GAMES
EOF

  [ -n "$GO_LIST" ] || GO_LIST=" — (нет GO, см. бейджи в карточках)"
runs_html=$(printf '%s\n' "$runs" | awk -F'\t' 'NR<=12 && NF>=3 {c="#9ca3af"; if($2=="success")c="#16a34a"; if($2=="failure")c="#dc2626"; printf "<tr><td><a href=\"%s\">%s</a></td><td style=\"color:%s\">%s</td></tr>\n", $3, $1, c, $2}')
if [ "$gdfresh" = "1" ] && [ -n "$gdt" ]; then
  issues_html=$(printf '%s\n' "$gdt" | awk -F'\t' '$1=="issue"{printf "<li><a href=\"%s\">#%s</a> %s</li>\n", $4, $2, $3}')
else
  issues_html=$(apic 'issues?state=open&per_page=20' | py 'import sys,json
for i in json.load(sys.stdin):
    if "pull_request" not in i: print(str(i["number"]) + "\t" + i["title"] + "\t" + i["html_url"])' | awk -F'\t' '{printf "<li><a href=\"%s\">#%s</a> %s</li>\n", $3, $1, $2}')
  if [ -z "$issues_html" ] && [ -n "$gdt" ]; then
    issues_html=$(printf '%s\n' "$gdt" | awk -F'\t' '$1=="issue"{printf "<li><a href=\"%s\">#%s</a> %s</li>\n", $4, $2, $3}')
  elif [ -z "$issues_html" ] && [ -n "$gd" ]; then
    issues_html=$(printf '%s' "$gd" | py 'import sys,json
try:
    for i in json.load(sys.stdin).get("issues", []): print(str(i["number"]) + "\t" + i["title"] + "\t" + i["url"])
except Exception: pass' | awk -F'\t' '{printf "<li><a href=\"%s\">#%s</a> %s</li>\n", $3, $1, $2}')
  fi
fi
[ -n "$issues_html" ] || issues_html="<li>нет открытых issues</li>"
n_issues=$(printf '%s\n' "$issues_html" | grep -c '<li><a' || true)
n_alerts=$((n_ci_fail + n_issues))
if [ "$n_alerts" -gt 0 ]; then alertc="#dc2626"; else alertc="#16a34a"; fi
ci_tip="CI: зеленых $n_ci_ok/$n_games, падений $n_ci_fail, открытых issues $n_issues — клик раскроет панель алертов"
cicol="#16a34a"; [ "$n_ci_fail" -gt 0 ] && cicol="#dc2626"
badgecls=""; [ "$n_alerts" -gt 0 ] && badgecls="pulse"
builds_html=$(git -C "$ROOT" log --format='%h|%s' -10 2>/dev/null | awk -F'|' '{s=$2; gsub(/&/,"\\&amp;",s); gsub(/</,"\\&lt;",s); gsub(/>/,"\\&gt;",s); printf "<div class=\"bh\"><b>%s</b> %s</div>\n", $1, s}')
[ -n "$builds_html" ] || builds_html='<div class="bh">нет данных git log</div>'

cat > "$OUT" <<HTML
<!DOCTYPE html>
<html lang="ru" data-theme="dark" data-skin="ref">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>drmRobloxStudio — управление играми</title>
<style>
:root,[data-theme="light"]{--bg:#f3f4f6;--fg:#111827;--card:#ffffff;--muted:#6b7280;--accent:#2563eb;--accent2:#8b5cf6;--border:#e5e7eb}
[data-skin="neon"]{--bg:#07090f;--card:#0e1220;--fg:#e8ecf5;--muted:#8b93a7;--accent:#22d3ee;--accent2:#a78bfa;--border:#1c2336}
*{box-sizing:border-box} body{margin:0;background:var(--bg);color:var(--fg);font-family:system-ui,Segoe UI,sans-serif;display:flex;flex-direction:column;min-height:100vh}
[data-skin="neon"] body{background-color:var(--bg);background-image:radial-gradient(1100px 520px at 75% -12%,rgba(167,139,250,.22),transparent),radial-gradient(850px 420px at 8% -10%,rgba(34,211,238,.18),transparent),radial-gradient(900px 500px at 50% 115%,rgba(34,211,238,.08),transparent),linear-gradient(rgba(34,211,238,.05) 1px,transparent 1px),linear-gradient(90deg,rgba(34,211,238,.05) 1px,transparent 1px);background-size:auto,auto,auto,44px 44px,44px 44px}
#viewGames,#viewMkt,#viewSet{flex:1 0 auto;width:100%}
#toasts{position:fixed;right:16px;bottom:16px;z-index:200;display:flex;flex-direction:column;gap:8px;max-width:min(380px,90vw)}
.toast{background:#111827;color:#f9fafb;border-left:4px solid var(--accent);border-radius:8px;padding:10px 14px;font-size:13px;line-height:1.4;box-shadow:0 6px 18px rgba(0,0,0,.35);opacity:1;transform:translateY(0);transition:opacity .5s ease,transform .5s ease;overflow-wrap:anywhere}
.toast.err{border-left-color:#dc2626}.toast.ok{border-left-color:#16a34a}
.toast.hide{opacity:0;transform:translateY(10px)}
#mktTable,#ciPanel{overflow-x:auto}
@media (max-width:860px){header{flex-wrap:wrap;gap:8px;padding:12px 16px}h1{font-size:17px}header>div:last-child{flex-wrap:wrap;gap:6px}#updNote{display:none}
.kpis{padding:12px 16px;gap:8px}.kpi{min-width:0;flex:1 1 30%;padding:10px 12px}.kpi b{font-size:18px}
.grid{grid-template-columns:1fr;padding:0 16px 16px}section.manual{margin:0 16px 16px;padding:12px 14px}
.gbar .gl{width:110px}.gbar .gv{width:150px;font-size:11px}footer{padding:8px 16px;font-size:11px}
.gmodal-box{width:96%;padding:14px 16px}}
[data-skin="neon"] header{background:rgba(14,18,32,.85);backdrop-filter:blur(10px)}
[data-skin="neon"] .logo{background:linear-gradient(90deg,#22d3ee,#a78bfa);-webkit-background-clip:text;background-clip:text;color:transparent}
[data-skin="neon"] .kpi{border-radius:14px;box-shadow:0 0 24px rgba(34,211,238,.06)}
[data-skin="neon"] .kpi b{background:linear-gradient(90deg,#22d3ee,#a78bfa);-webkit-background-clip:text;background-clip:text;color:transparent}
[data-skin="neon"] .card{border-radius:14px;transition:transform .15s,border-color .15s,box-shadow .15s}
[data-skin="neon"] .card:hover{transform:translateY(-2px);border-color:var(--accent);box-shadow:0 0 24px rgba(34,211,238,.12)}
[data-skin="neon"] .btn{background:linear-gradient(90deg,#22d3ee,#a78bfa);color:#06121a;font-weight:600}
[data-skin="neon"] .gbar .gt{background:#141a2c}
[data-skin="neon"] .gbar .gf{background:linear-gradient(90deg,#22d3ee,#a78bfa)}
.dot{box-shadow:0 0 8px currentColor}
#tabGames,#mktBtn{border-radius:20px}
#mktBtn.on,#tabGames.on{background:linear-gradient(90deg,#22d3ee,#a78bfa);color:#06121a;border-color:transparent;font-weight:600}
[data-skin="neon"] header{box-shadow:0 0 34px rgba(34,211,238,.10);border-bottom:1px solid rgba(34,211,238,.22)}
[data-skin="neon"] .logo{font-size:22px;filter:drop-shadow(0 0 14px rgba(34,211,238,.5))}
[data-skin="neon"] .kpi{border:1px solid rgba(34,211,238,.22);box-shadow:0 0 30px rgba(34,211,238,.10)}
[data-skin="neon"] .kpi b{font-size:26px}
[data-skin="neon"] .kpi span{text-transform:uppercase;letter-spacing:.07em;font-size:10.5px}
[data-skin="neon"] .card{border:1px solid rgba(34,211,238,.16);box-shadow:0 0 20px rgba(34,211,238,.05)}
[data-skin="neon"] .card:hover{border-color:var(--accent);box-shadow:0 0 34px rgba(34,211,238,.22)}
[data-skin="neon"] #tabGames,[data-skin="neon"] #mktBtn{padding:7px 16px;border-color:rgba(34,211,238,.3)}
[data-skin="neon"] #mktBtn.on,[data-skin="neon"] #tabGames.on{box-shadow:0 0 16px rgba(34,211,238,.45)}
[data-skin="neon"] header button{border-color:rgba(34,211,238,.25)}
[data-skin="neon"] header button:hover{border-color:var(--accent);color:var(--accent);box-shadow:0 0 12px rgba(34,211,238,.25)}
[data-skin="neon"] .btn{box-shadow:0 0 14px rgba(34,211,238,.25)}
[data-skin="neon"] .btn:hover{box-shadow:0 0 24px rgba(34,211,238,.5)}
[data-skin="neon"] .pub-btn{border-color:rgba(34,211,238,.3);background:rgba(34,211,238,.06)}
[data-skin="neon"] section.manual{border:1px solid rgba(34,211,238,.16);box-shadow:0 0 20px rgba(34,211,238,.05)}
[data-skin="neon"] footer{background:rgba(14,18,32,.9);border-top:1px solid rgba(34,211,238,.22)}
[data-skin="neon"] ::-webkit-scrollbar{width:10px;height:10px}
[data-skin="neon"] ::-webkit-scrollbar-thumb{background:#1c2336;border-radius:6px}
[data-skin="neon"] ::-webkit-scrollbar-thumb:hover{background:#22d3ee}
[data-skin="neon"] .gmodal-box{border:1px solid rgba(34,211,238,.3);box-shadow:0 0 60px rgba(34,211,238,.25)}
[data-skin="neon"] a{color:var(--accent)}
[data-skin="neon"] .toast{box-shadow:0 8px 30px rgba(0,0,0,.6),0 0 18px rgba(34,211,238,.15)}
[data-skin="neon"]{color-scheme:dark}
.tabs{display:inline-flex;gap:3px;background:rgba(10,14,24,.75);border:1px solid rgba(34,211,238,.22);border-radius:22px;padding:3px}
[data-skin="neon"] #tabGames,[data-skin="neon"] #mktBtn{border-color:transparent;background:transparent}
[data-skin="neon"] .kpi,[data-skin="neon"] .card,[data-skin="neon"] section.manual{border:1px solid transparent;background:linear-gradient(var(--card),var(--card)) padding-box,linear-gradient(135deg,rgba(34,211,238,.5),rgba(167,139,250,.5)) border-box}
[data-skin="neon"] .card{border-radius:16px}
[data-skin="neon"] .card:hover{background:linear-gradient(var(--card),var(--card)) padding-box,linear-gradient(135deg,#22d3ee,#a78bfa) border-box}
[data-skin="neon"] .logo{font-weight:700}
[data-skin="neon"] .kpi b{font-weight:700}
[data-skin="neon"] .card-top b{font-size:14px}
[data-skin="neon"] .genre{background:rgba(34,211,238,.12);border-radius:20px;padding:2px 10px;color:var(--accent)}
[data-skin="neon"] .row{color:var(--muted)}
[data-skin="neon"] .row b{color:var(--fg)}
[data-skin="neon"] th{color:var(--muted);text-transform:uppercase;font-size:10.5px;letter-spacing:.06em}
[data-skin="neon"] code{background:rgba(34,211,238,.08);color:var(--accent)}
#setBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:20px;padding:6px 12px;cursor:pointer;font-size:13px}
#tabGames,#mktBtn,#setBtn{border-radius:20px}
[data-skin="neon"] #tabGames,[data-skin="neon"] #mktBtn,[data-skin="neon"] #setBtn{border-color:transparent;background:transparent;padding:7px 16px}
.skins{display:flex;gap:10px;flex-wrap:wrap}
.skin{display:flex;flex-direction:column;gap:4px;align-items:flex-start;border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:12px;padding:10px 14px;cursor:pointer;font:inherit;min-width:160px;text-align:left}
.skin small{color:var(--muted)}
.skin.on{border-color:var(--accent);box-shadow:0 0 14px rgba(34,211,238,.25)}
.sw{width:100%;height:34px;border-radius:8px;display:block;border:1px solid var(--border)}
.sw-neon{background:radial-gradient(90px 34px at 70% 0,rgba(167,139,250,.55),transparent),radial-gradient(90px 34px at 8% 0,rgba(34,211,238,.55),transparent),#07090f}
.sw-ref{background:linear-gradient(135deg,#121212 52%,#0b2437 52% 70%,#00bfff 70% 88%,#7cfc00 88%)}
.sw-light{background:linear-gradient(180deg,#ffffff,#eff4ff)}
.sw-compact{background:repeating-linear-gradient(0deg,#101a2e 0 6px,#0b1220 6px 12px)}
[data-skin="light"] .kpi,[data-skin="light"] .card,[data-skin="light"] section.manual{border-radius:16px;box-shadow:0 1px 3px rgba(15,23,42,.08)}
[data-skin="light"] .card:hover{box-shadow:0 6px 18px rgba(15,23,42,.12)}
[data-skin="light"] .tabs{background:#eff4ff;border:0;padding:4px;border-radius:12px}
[data-skin="light"] #tabGames,[data-skin="light"] #mktBtn,[data-skin="light"] #setBtn{border-radius:9px;padding:6px 16px}
[data-skin="light"] .btn{border-radius:9px;box-shadow:none}
[data-skin="compact"]{--bg:#0b1220;--card:#101a2e;--fg:#dbe4f3;--muted:#7c8aa5;--accent:#38bdf8;--accent2:#38bdf8;--border:#1d2c47;color-scheme:dark}
[data-skin="compact"] body{font-family:"Cascadia Code",Consolas,monospace;font-size:13px;background:var(--bg)}
[data-skin="compact"] header{padding:10px 18px}
[data-skin="compact"] .logo{font-size:15px}
[data-skin="compact"] .kpis{display:grid;grid-template-columns:repeat(auto-fit,minmax(120px,1fr));gap:8px;padding:12px 18px}
[data-skin="compact"] .kpi{border-radius:8px;padding:8px 12px;box-shadow:none}
[data-skin="compact"] .kpi b{font-size:18px}
[data-skin="compact"] .kpi span{font-size:10px}
[data-skin="compact"] .grid{grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:10px;padding:0 18px 14px}
[data-skin="compact"] .card{border-radius:8px;padding:10px 12px;box-shadow:none;border-left:3px solid #4ade80}
[data-skin="compact"] .card.alert{border-left-color:#fb7185}
[data-skin="compact"] .card-top b{font-size:13px}
[data-skin="compact"] .genre{background:none;padding:0;font-size:10px}
[data-skin="compact"] .row{font-size:11px}
[data-skin="compact"] .btn{border-radius:5px;padding:3px 9px;font-size:11px;box-shadow:none}
[data-skin="compact"] section.manual{margin:0 18px 14px;border-radius:8px;padding:12px 14px}
[data-skin="compact"] .tabs{border-radius:8px;padding:2px}
[data-skin="compact"] #tabGames,[data-skin="compact"] #mktBtn,[data-skin="compact"] #setBtn{border-radius:6px;padding:4px 10px}
[data-skin="compact"] h2{font-size:13px}
[data-skin="compact"] footer{font-size:10.5px;padding:6px 18px}
header{position:sticky;top:0;z-index:40;display:flex;justify-content:space-between;align-items:center;padding:16px 24px;background:var(--card);border-bottom:1px solid var(--border)}
h1{font-size:20px;margin:0} .sub{color:var(--muted);font-size:13px}
#themeBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer}
#ciBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#updBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#qaBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#ciBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#updNote{max-width:340px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;display:inline-block;vertical-align:middle}
[data-tip]{position:relative}
[data-tip]:hover::after,[data-tip].pin::after{content:attr(data-tip);position:absolute;top:calc(100% + 8px);left:50%;transform:translateX(-50%);background:#111827;color:#f9fafb;padding:8px 10px;border-radius:8px;font-size:12px;line-height:1.45;max-width:320px;width:max-content;white-space:normal;text-align:left;z-index:60;box-shadow:0 4px 14px rgba(0,0,0,.3);pointer-events:none}
.srvdot{width:10px;height:10px;border-radius:50%;background:#9ca3af;display:inline-block;flex:none}
.srvdot.ok{background:#16a34a}.srvdot.err{background:#dc2626}
#autoBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#mktBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#tabGames{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
.card.alert{border-color:#dc2626;animation:alertPulse 1.6s infinite}
@keyframes alertPulse{0%,100%{box-shadow:0 0 0 0 rgba(220,38,38,0)}50%{box-shadow:0 0 0 3px rgba(220,38,38,.5)}}
#ciBadge.pulse{animation:badgePulse 1.5s infinite}
@keyframes badgePulse{0%,100%{transform:scale(1)}50%{transform:scale(1.3)}}
.gmodal{display:none;position:fixed;inset:0;background:rgba(0,0,0,.45);z-index:100;align-items:center;justify-content:center}
.gmodal-box{background:var(--card);color:var(--fg);border:1px solid var(--border);border-radius:14px;max-width:640px;width:92%;max-height:80vh;overflow:auto;padding:18px 22px;position:relative}
#gmodalX{position:absolute;top:10px;right:12px;cursor:pointer;color:var(--muted);font-size:16px}
.gname{cursor:pointer}.gname:hover{color:var(--accent)}
h4{font-size:13px;margin:10px 0 4px}
.gbar{display:flex;align-items:center;gap:8px;margin:3px 0;font-size:12px}
.gbar .gl{width:150px;flex:none;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.gbar .gt{flex:1;background:var(--bg);border-radius:6px;height:14px;overflow:hidden}
.gbar .gf{display:block;height:100%;background:var(--accent)}
.gbar .gv{width:230px;flex:none;text-align:right;color:var(--muted)}
.chip{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:20px;padding:4px 12px;cursor:pointer;font-size:12px}
.chip.on{background:var(--accent);color:#fff;border-color:var(--accent)}
.chips{display:inline-flex;gap:6px;flex-wrap:wrap;margin-left:8px;vertical-align:middle}
button{font:inherit}
.pub-btn{background:var(--bg);color:var(--fg);border:1px solid var(--border);white-space:nowrap}
.pub-btn:hover{border-color:var(--accent);color:var(--accent)}
.pub-btn:disabled{opacity:.6;cursor:wait}
#ciBadge{color:#fff;border-radius:10px;padding:1px 7px;font-size:11px;margin-left:6px}
.kpis{display:flex;gap:12px;padding:16px 24px;flex-wrap:wrap}
.kpi{background:var(--card);border:1px solid var(--border);border-radius:12px;padding:12px 18px;min-width:140px}
.kpi b{font-size:22px;display:block} .kpi span{color:var(--muted);font-size:12px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:14px;padding:0 24px 24px}
.card{background:var(--card);border:1px solid var(--border);border-radius:12px;padding:14px}
.card-top{display:flex;align-items:center;gap:8px} .dot{width:10px;height:10px;border-radius:50%}
.genre{color:var(--muted);font-size:12px;margin-left:auto}
.muted{color:var(--muted);font-size:12px;margin:6px 0} code{background:var(--bg);padding:1px 5px;border-radius:4px;font-size:12px}
.row{display:flex;gap:12px;font-size:13px;flex-wrap:wrap;margin-top:6px}
.btn{display:inline-block;background:var(--accent);color:#fff;text-decoration:none;border-radius:8px;padding:5px 10px;font-size:12px;margin-top:8px;margin-right:6px}
section.manual{margin:0 24px 24px;background:var(--card);border:1px solid var(--border);border-radius:12px;padding:14px 18px}
section.manual h2{font-size:15px;margin:0 0 8px} section.manual li{font-size:13px;margin:4px 0} details{border:1px solid var(--border);border-radius:8px;margin:8px 0;padding:6px 12px;background:var(--bg)} summary{cursor:pointer;font-weight:600;font-size:13px} details ul{margin:6px 0;padding-left:18px} details li{font-size:13px;margin:4px 0} details code{background:var(--card);padding:1px 5px;border-radius:4px;font-size:12px}
footer{position:sticky;bottom:0;z-index:40;background:var(--card);border-top:1px solid var(--border);color:var(--muted);font-size:12px;padding:8px 24px}
.buildbtn{cursor:pointer;color:var(--accent)}
.buildhist{display:none;position:absolute;bottom:105%;left:24px;background:var(--card);border:1px solid var(--border);border-radius:8px;padding:8px 12px;font-size:12px;box-shadow:0 4px 14px rgba(0,0,0,.25);max-height:280px;overflow:auto;min-width:340px;text-align:left}
.buildhist.open{display:block}
.bh{padding:2px 0;border-bottom:1px solid var(--border)} table{border-collapse:collapse;font-size:12px;margin-top:6px} td{padding:2px 10px 2px 0;border-bottom:1px solid var(--border)} a{color:var(--accent)}
@property --ng{syntax:"<angle>";initial-value:0deg;inherits:false}
[data-skin="neon"] body{animation:bgdrift 22s linear infinite}
@keyframes bgdrift{from{background-position:0 0,0 0,0 0,0 0,0 0}to{background-position:0 0,0 0,0 0,44px 44px,44px 44px}}
[data-skin="neon"] header{background:linear-gradient(180deg,rgba(15,19,34,.94),rgba(10,13,24,.9));box-shadow:0 0 44px rgba(34,211,238,.16),inset 0 -1px 0 rgba(34,211,238,.4)}
[data-skin="neon"] .logo{font-size:24px;font-weight:800;background:linear-gradient(90deg,#22d3ee,#a78bfa,#22d3ee);background-size:220% 100%;-webkit-background-clip:text;background-clip:text;color:transparent;filter:drop-shadow(0 0 16px rgba(34,211,238,.6));animation:ngflow 7s linear infinite}
@keyframes ngflow{to{background-position:220% 0}}
[data-skin="neon"] .tabs{border-color:rgba(34,211,238,.35);box-shadow:0 0 20px rgba(34,211,238,.18),inset 0 0 14px rgba(167,139,250,.1)}
[data-skin="neon"] #tabGames.on,[data-skin="neon"] #mktBtn.on,[data-skin="neon"] #setBtn.on{background:linear-gradient(90deg,#22d3ee,#a78bfa);color:#06121a;font-weight:700;box-shadow:0 0 20px rgba(34,211,238,.65),0 0 34px rgba(167,139,250,.35)}
[data-skin="neon"] header button{transition:box-shadow .15s,color .15s,border-color .15s}
[data-skin="neon"] header button:hover{color:var(--accent);border-color:var(--accent);box-shadow:0 0 18px rgba(34,211,238,.45)}
[data-skin="neon"] .kpi,[data-skin="neon"] .card,[data-skin="neon"] section.manual{border:1px solid transparent;background:linear-gradient(var(--card),var(--card)) padding-box,conic-gradient(from var(--ng),rgba(34,211,238,.65),rgba(167,139,250,.65),rgba(34,211,238,.65)) border-box;animation:ngspin 7s linear infinite}
@keyframes ngspin{to{--ng:360deg}}
[data-skin="neon"] .kpi b{font-size:30px;font-weight:800;background:linear-gradient(90deg,#22d3ee,#a78bfa);-webkit-background-clip:text;background-clip:text;color:transparent;filter:drop-shadow(0 0 12px rgba(34,211,238,.4))}
[data-skin="neon"] .card:hover{transform:translateY(-3px);box-shadow:0 0 44px rgba(34,211,238,.3),0 14px 34px rgba(0,0,0,.55)}
[data-skin="neon"] .card.alert{border:1px solid transparent;background:linear-gradient(var(--card),var(--card)) padding-box,conic-gradient(from var(--ng),rgba(248,113,113,.9),rgba(34,211,238,.5),rgba(248,113,113,.9)) border-box;animation:ngspin 3s linear infinite,alertPulse 1.6s infinite}
[data-skin="neon"] .btn{background:linear-gradient(90deg,#22d3ee,#a78bfa);background-size:160% 100%;color:#06121a;font-weight:700;box-shadow:0 0 18px rgba(34,211,238,.4),0 0 32px rgba(167,139,250,.22);transition:box-shadow .15s,background-position .25s}
[data-skin="neon"] .btn:hover{background-position:100% 0;box-shadow:0 0 30px rgba(34,211,238,.65),0 0 50px rgba(167,139,250,.35)}
[data-skin="neon"] .pub-btn{border:1px solid transparent;background:linear-gradient(var(--card),var(--card)) padding-box,linear-gradient(135deg,rgba(52,211,153,.8),rgba(34,211,238,.8)) border-box}
[data-skin="neon"] .pub-btn:hover{color:var(--fg);box-shadow:0 0 20px rgba(52,211,153,.4)}
[data-skin="neon"] .chip.on{background:linear-gradient(90deg,#22d3ee,#a78bfa);color:#06121a;border-color:transparent;font-weight:700;box-shadow:0 0 16px rgba(34,211,238,.55)}
[data-skin="neon"] .chip:hover{border-color:var(--accent);box-shadow:0 0 10px rgba(34,211,238,.25)}
[data-skin="neon"] .gbar .gt{background:#0a0f1c;box-shadow:inset 0 0 8px rgba(34,211,238,.12)}
[data-skin="neon"] .gbar .gf{background:linear-gradient(90deg,#22d3ee,#a78bfa);box-shadow:0 0 14px rgba(34,211,238,.65)}
[data-skin="neon"] footer{background:rgba(10,13,24,.94);box-shadow:0 -8px 34px rgba(34,211,238,.12),inset 0 1px 0 rgba(34,211,238,.4)}
[data-skin="neon"] h2{text-shadow:0 0 10px rgba(34,211,238,.25)}
[data-skin="neon"] td{border-bottom:1px solid rgba(34,211,238,.12)}
[data-skin="neon"] [data-tip]:hover::after,[data-skin="neon"] [data-tip].pin::after{background:#0b1120;color:#e8ecf5;border:1px solid rgba(34,211,238,.45);box-shadow:0 0 26px rgba(34,211,238,.3),0 6px 18px rgba(0,0,0,.6)}
[data-skin="neon"] .toast{background:rgba(13,18,32,.96);border:1px solid rgba(34,211,238,.3);border-left:4px solid var(--accent);box-shadow:0 10px 34px rgba(0,0,0,.65),0 0 24px rgba(34,211,238,.25)}
[data-skin="neon"] .toast.err{border-left-color:#f87171;box-shadow:0 10px 34px rgba(0,0,0,.65),0 0 24px rgba(248,113,113,.3)}
[data-skin="neon"] .toast.ok{border-left-color:#34d399;box-shadow:0 10px 34px rgba(0,0,0,.65),0 0 24px rgba(52,211,153,.3)}
[data-skin="neon"] .gmodal-box{border:1px solid rgba(34,211,238,.4);box-shadow:0 0 80px rgba(34,211,238,.3),0 0 140px rgba(167,139,250,.18)}
[data-skin="neon"] .skin.on{border-color:var(--accent);box-shadow:0 0 20px rgba(34,211,238,.45)}
[data-skin="neon"] .srvdot.ok{background:#34d399;box-shadow:0 0 10px #34d399}
[data-skin="neon"] .srvdot.err{background:#f87171;box-shadow:0 0 10px #f87171}
[data-skin="neon"] ::-webkit-scrollbar-thumb{background:linear-gradient(180deg,#22d3ee,#a78bfa);box-shadow:0 0 8px rgba(34,211,238,.5)}
[data-skin="neon"] a{text-shadow:0 0 8px rgba(34,211,238,.4)}
[data-skin="neon"] .buildhist{border:1px solid rgba(34,211,238,.35);box-shadow:0 0 30px rgba(34,211,238,.25)}
[data-skin="neon"] details{border-color:rgba(34,211,238,.25)}
[data-skin="ref"]{--bg:#121212;--card:#1a1a1a;--fg:#f5f5f5;--muted:#a0a0a0;--accent:#00bfff;--accent2:#7cfc00;--border:#2a2a2a;color-scheme:dark}
[data-skin="ref"] body{background:var(--bg)}
[data-skin="ref"] header{background:#161616;border-bottom:1px solid #262626;box-shadow:none}
[data-skin="ref"] .logo{background:none;-webkit-background-clip:initial;background-clip:initial;color:var(--fg);filter:none;font-weight:800}
[data-skin="ref"] .logo .lg-a{color:#e8e8e8}
[data-skin="ref"] .logo .lg-b{color:#00bfff}
[data-skin="ref"] .logo .lg-c{color:#7cfc00}
[data-skin="ref"] .logo .lg-d{color:var(--muted);font-weight:400}
[data-skin="ref"] .tabs{background:#1a1a1a;border:1px solid #2a2a2a;border-radius:10px;padding:3px;box-shadow:none}
[data-skin="ref"] #tabGames,[data-skin="ref"] #mktBtn,[data-skin="ref"] #setBtn{border:0;background:transparent;color:#cfcfcf;border-radius:7px;padding:6px 14px}
[data-skin="ref"] #tabGames.on,[data-skin="ref"] #mktBtn.on,[data-skin="ref"] #setBtn.on{background:#0284c7;color:#fff;font-weight:600;box-shadow:none}
[data-skin="ref"] header button{border:0;background:transparent;color:#bdbdbd;border-radius:8px}
[data-skin="ref"] header button:hover{color:#00bfff;background:#222;box-shadow:none}
[data-skin="ref"] .kpi{background:#1a1a1a;border:1px solid #2a2a2a;border-radius:10px;box-shadow:none;padding:12px 16px}
[data-skin="ref"] .kpi b{font-size:24px;font-weight:800}
[data-skin="ref"] .kpi:nth-child(1){border-color:rgba(0,191,255,.55);box-shadow:0 0 16px rgba(0,191,255,.25)}
[data-skin="ref"] .kpi:nth-child(1) b{color:#00bfff}
[data-skin="ref"] .kpi:nth-child(2) b{color:#ffffff}
[data-skin="ref"] .kpi:nth-child(3){border-color:rgba(0,255,136,.4);box-shadow:0 0 16px rgba(0,255,136,.18)}
[data-skin="ref"] .kpi:nth-child(3) b{color:#00ff88}
[data-skin="ref"] .kpi:nth-child(4){border-color:rgba(255,107,53,.5);box-shadow:0 0 16px rgba(255,107,53,.2)}
[data-skin="ref"] .kpi:nth-child(4) b{color:#ff6b35}
[data-skin="ref"] .kpi:nth-child(5){border-color:rgba(255,215,0,.45);box-shadow:0 0 16px rgba(255,215,0,.18)}
[data-skin="ref"] .kpi:nth-child(5) b{color:#ffd700}
[data-skin="ref"] .kpi span{color:#a0a0a0;text-transform:uppercase;font-size:10.5px;letter-spacing:.06em}
[data-skin="ref"] .card{background:#1e1e1e;border:1px solid #2a2a2a;border-radius:6px;box-shadow:none;padding:12px}
[data-skin="ref"] .card:hover{transform:translateY(-2px);border-color:#00bfff;box-shadow:0 6px 16px rgba(0,0,0,.4)}
[data-skin="ref"] .card.alert{border-color:#ff5555;animation:alertPulse 1.6s infinite}
[data-skin="ref"] .dot{box-shadow:0 0 0 2px rgba(255,255,255,.85),0 0 6px currentColor}
[data-skin="ref"] .genre{background:#2a2a2a;color:#a0a0a0;border-radius:4px;padding:1px 8px;font-size:11px}
[data-skin="ref"] .btn{background:#00bfff;color:#06121a;border-radius:4px;font-weight:600;box-shadow:none;margin-top:6px}
[data-skin="ref"] .btn:hover{background:#00a3e0;box-shadow:none}
[data-skin="ref"] .pub-btn{background:transparent;border:1px solid #3a3a3a;color:#cfcfcf;border-radius:4px}
[data-skin="ref"] .pub-btn:hover{border-color:#00bfff;color:#7dd3fc;background:rgba(0,191,255,.08)}
[data-skin="ref"] .chip{border-radius:6px}
[data-skin="ref"] .chip.on{background:#0284c7;color:#fff;border-color:#0284c7}
[data-skin="ref"] section.manual{background:#1a1a1a;border:1px solid #2a2a2a;border-radius:8px;box-shadow:none}
[data-skin="ref"] footer{background:#161616;border-top:1px solid #262626;box-shadow:none}
[data-skin="ref"] [data-tip]:hover::after,[data-skin="ref"] [data-tip].pin::after{background:#1e1e1e;color:#eee;border:1px solid #3a3a3a;box-shadow:0 6px 16px rgba(0,0,0,.5)}
[data-skin="ref"] .toast{background:#1e1e1e;color:#f5f5f5;border:1px solid #2a2a2a;border-left:4px solid #00bfff;box-shadow:0 6px 18px rgba(0,0,0,.5)}
[data-skin="ref"] .toast.err{border-left-color:#ff5555}
[data-skin="ref"] .toast.ok{border-left-color:#00ff88}
[data-skin="ref"] .gmodal-box{background:#1a1a1a;border:1px solid #2a2a2a;border-radius:10px;box-shadow:0 12px 40px rgba(0,0,0,.6)}
[data-skin="ref"] .skin{background:#1e1e1e;border:1px solid #2a2a2a;border-radius:8px}
[data-skin="ref"] .skin.on{border-color:#00bfff;box-shadow:none;background:#0b2437}
[data-skin="ref"] a{color:#00bfff;text-shadow:none}
[data-skin="ref"] code{background:#2a2a2a;color:#7dd3fc}
[data-skin="ref"] th{color:#a0a0a0;text-transform:uppercase;font-size:10.5px;letter-spacing:.06em}
[data-skin="ref"] td{border-bottom:1px solid #262626}
[data-skin="ref"] .gbar .gt{background:#2a2a2a;box-shadow:none}
[data-skin="ref"] .gbar .gf{background:#00bfff;box-shadow:none}
[data-skin="ref"] ::-webkit-scrollbar-thumb{background:#3a3a3a;box-shadow:none}
[data-skin="ref"] ::-webkit-scrollbar-thumb:hover{background:#00bfff}
[data-skin="ref"] .buildhist{background:#1a1a1a;border:1px solid #2a2a2a;box-shadow:0 8px 24px rgba(0,0,0,.5)}
[data-skin="ref"] details{border-color:#2a2a2a}
[data-skin="ref"] .srvdot.ok{background:#00ff88;box-shadow:0 0 6px #00ff88}
[data-skin="ref"] .srvdot.err{background:#ff5555;box-shadow:0 0 6px #ff5555}
</style>
</head>
<body>
<header>
  <div><h1 class="logo"><span class="lg-a">drm</span><span class="lg-b">AIcu</span> <span class="lg-c">Studio</span> <span class="lg-d"> — управление играми</span></h1><div class="sub">ветки vibe/g01–g10 · репозиторий $REPO · локальная папка: $ROOT · <b>build $VER</b> · <span class="muted">origin/main</span> <b>$RVER</b> · сборка $STAMP</div></div>
  <div style="display:flex;gap:8px">
    <span id="srvDot" class="srvdot" data-tip="сервер: file:// — запусти start.bat в корне репо"></span> <button id="updBtn" data-tip="git fetch + pull --ff-only; если есть обновления — панель перегенерируется и перезагрузится сама">🔄 Обновить</button>
    <button id="qaBtn" data-tip="QA всех веток: sh tools/qa-all.sh (через сервер)">QA</button>
    <button id="ciBtn" data-tip="$ci_tip">CI · алерты<span id="ciBadge" class="$badgecls" style="background:$alertc">$n_alerts</span></button> <div class="tabs"><button id="tabGames" class="on" data-tip="Вкладка «Игры» — карточки g01–g10, CI, PR, публикации">🎮 игры</button> <button id="mktBtn" data-tip="Рынок Roblox (чужие игры): топ-списки, жанры, онлайн CCU, визиты всего, рейтинг. DAU/WAU Roblox не отдаёт — панель замеряет ΣCCU каждые 60с (сэмплы 7д). Нужен сервер start.bat (/rbx прокси к публичным API).">📊 рынок</button><button id="setBtn" data-tip="Настройки: выбор скина панели (неон-аркада / светлый SaaS / компактный), переключается также кнопкой 🌃 в шапке">⚙️</button></div> <span id="updNote" class="muted" style="font-size:12px"></span>
    <button id="autoBtn" data-tip="автообновление панели каждые 120с (только http-режим start.bat): /update (fetch+pull --ff-only) → при новом build /regen + reload. Клик — вкл/выкл, сохраняется в localStorage. Публикация игр — ТОЛЬКО по кнопке в карточке.">⏱ авто вкл</button> <button id="themeBtn" data-tip="тема светлая/темная, сохраняется в localStorage">☀️ светлая</button>
  </div>
</header>
<div id="viewGames">
$BANNER
<div class="kpis">
  <div class="kpi"><b>$n_games</b><span>игр в репозитории</span></div>
  <div class="kpi"><b>$n_pr</b><span>открытых PR</span></div>
  <div class="kpi"><b>$n_ci_ok/$n_games</b><span>CI зелёный</span></div>
  <div class="kpi"><b>$n_go/$n_games</b><span>публикация GO</span></div>
  <div class="kpi"><b>—</b><span>Earned Robux (Open Cloud)</span></div>
  <div class="kpi"><b id="kpi-roi">—</b><span>ROI портфеля</span></div>
</div>
<section class="manual" id="ciPanel" style="display:none"><h2>CI и алерты <span class="muted">(последние 12 запусков + открытые issues — открывается кнопкой в шапке)</span></h2><div class="row">
<div style="flex:1;min-width:340px"><b>Последние запуски CI</b><table>$runs_html</table></div>
<div style="flex:1;min-width:340px"><b>Открытые issues (ci-alert / stale)</b><ul>$issues_html</ul></div>
</div></section>
<div style="padding:0 24px 12px"><input id="filter" placeholder="поиск по играм..." style="background:var(--card);color:var(--fg);border:1px solid var(--border);border-radius:8px;padding:7px 12px;width:280px"> <select id="sortSel" style="background:var(--card);color:var(--fg);border:1px solid var(--border);border-radius:8px;padding:7px 12px"><option value="p0">сортировка: P0 + алерты сверху</option><option value="name">по имени</option><option value="date">по дате коммита</option></select> <span class="chips" id="chips"><button class="chip on" data-f="all">все</button><button class="chip" data-f="p0">P0</button><button class="chip" data-f="cifail">CI красный</button><button class="chip" data-f="notgo">не GO</button></span></div>
<div class="grid">$ROWS
</div>
<section class="manual" id="money"><h2>Деньги по портфелю (сумма из per-game страниц, localStorage)</h2><div class="row" id="portfolio-money">—</div><div class="muted">ввод: кнопка «Игра →» на карточке → блок «Деньги / ROI» · эксперименты и журнал: <a href="https://github.com/$REPO/blob/main/docs/MONETIZATION.md">docs/MONETIZATION.md</a></div></section>
<section class="manual">
  <h2>Пошаговые инструкции (подробный гайд — docs/STEPS.md в репо)</h2>
  <details open>
    <summary>0. Установка (один раз)</summary>
    <ul>
      <li>Git for Windows (дает git и Git Bash sh.exe — start.bat найдет сам)</li>
      <li>GitHub CLI gh + авторизация: <code>gh auth login</code></li>
      <li>Python 3 — локальный lua QA</li>
      <li>Roblox Studio + аккаунт владельца; браузер для панели и Creator Dashboard</li>
    </ul>
  </details>
  <details open>
    <summary>1. Ежедневный старт</summary>
    <ul>
      <li><code>cd G:\Mega\git\-drm-ROBLOX-games</code></li>
      <li><code>git checkout vibe/studio-panel-2fbc9b</code></li>
      <li><b>start.bat</b> (в корне репо) — обновление + перезапуск панели одним файлом: fetch + pull --ff-only, ТОЛЬКО этот репо, без push</li>
      <li><b>start.bat</b> (в корне репо, двойной клик) — генерирует studio.html, поднимает сервер скрыто и открывает http://127.0.0.1:8377/ в браузере</li>
      <li>Быстрый статус в Git Bash: <code>sh tools/check.sh</code></li>
    </ul>
  </details>
  <details>
    <summary>2. Работа над игрой (пример: g01 — ветка vibe/g01-star-forge-adb8c0, PR #1)</summary>
    <ul>
      <li><code>git fetch origin</code> → <code>git checkout vibe/gXX-...-adb8c0</code> → <code>start.bat</code></li>
      <li>Правки: src/Game.lua (логика, магазин, ID), src/Core.lua, src/Pro.lua, src/Admin.lua, src/ClientUI.lua; docs/ROADMAP.md, docs/IDEAS.md</li>
      <li>QA перед пушем: <code>python3 tools/lua_check.py src/*.lua</code></li>
      <li><code>git add -A</code> → <code>git commit -m "feat(gXX): ..."</code> → <code>git push origin vibe/gXX-...-adb8c0</code></li>
      <li>CI зелёный (вкладка Actions / <code>gh run list</code>) → PR #N (draft) → review → merge в main</li>
    </ul>
  </details>
  <details>
    <summary>3. Публикация игры в Roblox — руками владельца (чек-лист: docs/PUBLISH.md на ветке игры)</summary>
    <ul>
      <li>Creator Dashboard: Game Pass x2 (199 R$) → <code>Core.PassId</code>; Developer Products → <code>PROD_COINS</code>/<code>PROD_PACK</code>; значки → <code>BADGES</code> в Pro.lua</li>
      <li>Studio: Core.lua → ReplicatedStorage, ClientUI.lua → StarterPlayerScripts, Game.lua → ServerScriptService; объекты мира по README игры</li>
      <li>Play Solo: без ошибок, покупки в pcall, save/load (DataStore Game_&lt;slug&gt;) работает</li>
      <li>File → Publish to Roblox: Playable, цена 0, uncopylocked; Configure → Icon + 3 превью</li>
      <li>Реклама: Sponsored Experience 100–500 R$ (бюджет \$100/игра)</li>
      <li>Метрики (Creator Hub → Analytics): D1 ≥ 30–40%, D7 ≥ 20%, конверсия 2–5%, Earned Robux</li>
      <li>DevEx при 30 000+ Earned Robux, 18+, W-9/W-8 → Finances → Cash Out</li>
    </ul>
  </details>
  <details>
    <summary>4. Обновление</summary>
    <ul>
      <li><code>start.bat</code> — обновляет только этот репо (fetch + pull --ff-only); push никогда; соседние папки не трогает</li>
    </ul>
  </details>
  <details>
    <summary>5. Правила и запреты</summary>
    <ul>
      <li>Секреты — только в env / secret store, никогда в репо (CI сканирует)</li>
      <li>Без cookie-автоматизации Roblox — бан аккаунта; publish/dashboard/DevEx только руками</li>
      <li>Без лутбоксов (436-ФЗ); только Game Pass + Developer Products + Premium Payouts</li>
      <li>Push только в -drm-ROBLOX-games; ветка PR #11 (vibe/multi-project-sync-2fbc9b) заморожена — не пушить</li>
    </ul>
  </details>
  <details>
    <summary>6. Автоматизация (tools)</summary>
    <ul>
      <li><code>sh tools/qa-all.sh</code> — QA всех 10 веток игр (lua + secret-scan) одной командой</li>
      <li><code>sh tools/publish-check.sh</code> — на ветке игры: GO/NO-GO перед публикацией</li>
      <li><code>sh tools/publish-status.sh [--fast]</code> — GO/NO-GO сразу по всем играм; в карточках панели бейдж «публикация»</li>
      <li><code>sh tools/status.sh</code> — одним кликом: PR-таблица + GO/NO-GO по всем играм (Git Bash: <code>sh tools/status.sh</code>)</li>
      <li><code>sh tools/merge-ready.sh [--do]</code> — все PR с CI green + mergeable: список или merge --squash (--do); gh auth или PAT (DRM_GH_TOKEN / ~/.ghrules.txt)</li>
      <li><code>sh tools/prs.sh [--ready-green]</code> — таблица PR #1–#10 + CI; --ready-green снимает draft у зелёных mergeable</li>
      <li><code>sh tools/opencloud.sh frenzy g01 60</code> — ServerFrenzy через Open Cloud MessagingService (ключ в env ROBLOX_CLOUD_KEY, universe в ROBLOX_UNIVERSE_MAP, не в репо)</li>
      <li><code>sh tools/opencloud.sh lb g01</code> — топ лидерборда LB_g01 (при наличии ключа попадает в карточку)</li>
      <li><code>start.bat watch 60</code> — панель сама перегенерируется каждые 60 сек</li>
      <li>Планировщика нет — все запуски ручные: <b>start.bat</b> (корень репо) и <code>sh tools/*.sh</code></li>
      <li><code>sh tools/ci-watch.sh 60</code> — мониторинг CI с toast-уведомлениями о падениях</li>
      <li><code>sh tools/lint-lua.sh src/*.lua</code> — анти-эксплойт линтер (то же в CI на игровых ветках)</li>
      <li><code>sh tools/new-game.sh g11 "Название" "жанр"</code> — новая игра из шаблона: ветка + draft PR одной командой</li>
      <li><code>sh tools/opencloud.sh stats g01</code> / <code>backup g01</code> / <code>ver g01</code> — мета-статы, бэкап LB+meta в JSON, последняя версия плейса; A/B — на странице игры в блоке «A/B покупки»</li>
      <li>одной командой: <code>sh tools/qa-all.sh + sh tools/prs.sh + sh tools/publish-status.sh --fast</code>, панель — <code>start.bat</code></li>
      <li>CI: auto-ready (зелёный PR → ready + auto-merge), nightly (QA + статус-страница gh-pages), ci-alert (issue при красном CI) — вкл. после merge ветки панели в main</li>
      <li>бэкап LB+meta per game: <code>sh tools/opencloud.sh backup &lt;slug&gt;</code> (Open Cloud), в папку backups рядом с репо</li>
      <li><code>sh tools/changelog.sh g01</code> — release notes игры между тегами g01-vN (теги ставит CI при merge PR)</li>
      <li>Панель: KPI «ROI портфеля» + секция «Деньги по портфелю» (сумма из per-game страниц); CI: webhook-алерт (secret DRM_ALERT_WEBHOOK), теги gXX-vN при merge, nightly валидирует HTML</li>
    </ul>
  </details>
  <details>
    <summary>7. Публикация игр и монетизация (ручной publish + Open Cloud)</summary>
    <ul>
      <li>Publish в Roblox — только руками (ToS): <a href="https://rojo.space/docs" target="_blank" rel="noopener">Rojo Sync</a> → Studio → Publish. Cookie-автоматизация = бан аккаунта.</li>
      <li>Ключи: <a href="https://create.roblox.com/dashboard/credentials" target="_blank" rel="noopener">Open Cloud API keys</a> → <code>tools\setenv-universe.bat</code> (Universe ID) + <code>ROBLOX_CLOUD_KEY</code> в env/secret store. Игры: <a href="https://create.roblox.com/dashboard/creations" target="_blank" rel="noopener">Creator Dashboard → Creations</a>. Open Cloud docs: <a href="https://create.roblox.com/docs/cloud/open-cloud" target="_blank" rel="noopener">create.roblox.com/docs/cloud/open-cloud</a></li>
      <li>После ручного publish — кнопка «Опубликовать»/«Снять» в карточке или <code>sh tools/opencloud.sh publish g01</code> / <code>unpublish g01</code> (Published↔Saved); версия плейса: <code>sh tools/opencloud.sh ver g01</code></li>
      <li>Монетизация — только Game Pass + Dev Products + Premium Payouts (436-ФЗ, без лутбоксов): <a href="https://create.roblox.com/dashboard/creations" target="_blank" rel="noopener">Creator Dashboard</a> → игра → Monetization, ID — в код. DevEx-вывод: <a href="https://create.roblox.com/devex" target="_blank" rel="noopener">DevEx</a> (только владелец 18+, W-8/W-9).</li>
      <li>Live-операции: <code>sh tools/opencloud.sh frenzy g01 60</code> · <code>notice</code> · <code>config</code> · <code>lb g01</code> · <code>backup g01</code> · <code>stats g01</code> — см. per-game страницу «Игра →».</li>
      <li><b>Ничего не публикуется автоматически</b> — только по кнопке «Опубликовать» в карточке игры (или вручную: sh tools/opencloud.sh publish g01). В CI/nightly публикации нет; расписания тоже нет.</li>
      <li>Сейчас GO (публиковать в первую очередь): <b>$GO_LIST</b> — бейдж «публикация» в карточках, чек-лист: кнопка «Чек-лист публикации».</li>
    </ul>
  </details>
  <details>
    <summary>8. Ссылки на настройки репо</summary>
    <ul>
      <li><a href="https://github.com/dreamkinRU/-drm-ROBLOX-games/settings" target="_blank" rel="noopener">Settings → General</a> — галка «Allow auto-merge» (раздел Pull requests): auto-ready.yml мержит зелёные PR сам</li>
      <li><a href="https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/rules" target="_blank" rel="noopener">Rulesets</a> — default-owner-approval, required reviews = 0</li>
      <li><a href="https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/secrets/actions" target="_blank" rel="noopener">Actions secrets</a> — ROBLOX_CLOUD_KEY, DRM_ALERT_WEBHOOK (никогда не в репо)</li>
      <li><a href="https://github.com/dreamkinRU/-drm-ROBLOX-games/settings/pages" target="_blank" rel="noopener">Pages</a> — ветка gh-pages → https://dreamkinRU.github.io/-drm-ROBLOX-games/</li>
      <li><a href="https://github.com/dreamkinRU/-drm-ROBLOX-games/actions/workflows/nightly.yml" target="_blank" rel="noopener">nightly.yml</a> — Run вручную обновляет panel-data в gh-pages (авто — 03:00 UTC)</li>
      <li><a href="https://github.com/dreamkinRU/-drm-ROBLOX-games/pulls" target="_blank" rel="noopener">PR #1–#10</a> · <a href="https://github.com/dreamkinRU/-drm-ROBLOX-games/actions" target="_blank" rel="noopener">Actions</a> · <a href="https://github.com/dreamkinRU/-drm-ROBLOX-games/branches" target="_blank" rel="noopener">Branches</a> · <a href="https://github.com/dreamkinRU/-drm-ROBLOX-games/tree/gh-pages" target="_blank" rel="noopener">gh-pages data</a></li>
    </ul>
  </details>
</section>
</div>
<div id="viewMkt" style="display:none"><section class="manual" id="mktPanel"><h2>📊 Рынок Roblox — чужие игры <span class="muted">(публичные API Roblox через /rbx, кэш 5 мин, только чтение)</span></h2>
<div class="row"><select id="mktSort" style="background:var(--card);color:var(--fg);border:1px solid var(--border);border-radius:8px;padding:7px 12px"></select> <button id="mktLoad" class="btn" style="margin-top:0">🔄 загрузить топ</button> <span id="mktNote" class="muted"></span></div>
<div class="muted" style="font-size:12px">DAU/WAU Roblox публично не отдаёт. Панель замеряет суммарный онлайн (CCU) топа каждые 60с и хранит сэмплы 7 дней в localStorage — тренд и min/max/avg за 24ч/7д ниже.</div>
<div id="mktCcu" class="muted" style="margin:6px 0"></div>
<h4>Жанры: где сейчас игроки — ΣCCU и визиты по жанрам</h4><div id="mktGenres"></div>
<h4>Топ игр выбранного списка</h4><div id="mktTable" class="muted">открой вкладку и нажми «🔄 загрузить топ»</div>
</section>
</div>
<div id="viewSet" style="display:none"><section class="manual"><h2>⚙️ Настройки панели</h2>
<h4>🎨 Скин — вариант оформления</h4>
<div class="skins">
<button class="skin on" data-skin="ref"><span class="sw sw-ref"></span><b>Референс</b><small>тёмный минимализм, три-цветный логотип</small></button>
<button class="skin" data-skin="neon"><span class="sw sw-neon"></span><b>Неон-аркада</b><small>тёмный + glow, по умолчанию</small></button>
<button class="skin" data-skin="light"><span class="sw sw-light"></span><b>Светлый SaaS</b><small>воздушный светлый</small></button>
<button class="skin" data-skin="compact"><span class="sw sw-compact"></span><b>Компактный</b><small>плотный дашборд</small></button>
</div>
<div class="muted" style="margin-top:8px">Скин применяется мгновенно и запоминается (localStorage «studio-skin»). Кнопка 🌃/☀️/⌗ в шапке циклически переключает скины.</div>
<h4>Авто</h4>
<div class="row"><span>⏱ автообновление каждые 120с — кнопка «авто» в шапке (вкл/выкл)</span><span>🔄 ручное обновление — кнопка «Обновить» в шапке</span></div>
</section></div>
<footer>⏱ сборка $STAMP · build <b id="buildBtn" class="buildbtn" data-tip="клик — последние 10 коммитов (git log)">$VER</b><div id="buildHist" class="buildhist">$builds_html</div> · игр $n_games · PR $n_pr · CI <b style="color:$cicol">$n_ci_ok/$n_games</b> (падений $n_ci_fail) · issues $n_issues · алертов $n_alerts · api $GH_SRC · данные: GitHub API + локальный git ($ROOT) · sh tools/studio.sh · если build не сменился — Ctrl+F5 / «🔄 Обновить»</footer>
<script>
(function(){var b=document.getElementById('themeBtn'),h=document.documentElement;
var SKINS=['ref','neon','light','compact'],NAMES={ref:'🔮 референс',neon:'🌃 неон',light:'☀️ светлый',compact:'⌗ компакт'};
function setSkin(s){h.setAttribute('data-skin',s);h.setAttribute('data-theme',s==='light'?'light':'dark');try{localStorage.setItem('studio-skin',s)}catch(e){}if(b)b.textContent=NAMES[s];document.querySelectorAll('.skin').forEach(function(x){x.classList.toggle('on',x.getAttribute('data-skin')===s)})}
window.drmSetSkin=setSkin;
if(b)b.onclick=function(){var c=h.getAttribute('data-skin')||'ref';setSkin(SKINS[(SKINS.indexOf(c)+1)%SKINS.length])};
try{var sk=localStorage.getItem('studio-skin')||'';if(!sk){var t=localStorage.getItem('studio-theme')||'';sk=(t==='light')?'light':'ref'}if(SKINS.indexOf(sk)<0)sk='ref';if(sk==='neon'&&!localStorage.getItem('drm-skin65')){sk='ref';try{localStorage.setItem('drm-skin65','1')}catch(e2){}}setSkin(sk)}catch(e){setSkin('ref')}})();
</script>
<script>
window.drmToast=function(msg,type){var box=document.getElementById('toasts');if(!box)return;
var t=document.createElement('div');t.className='toast '+(type||'');t.textContent=msg;box.appendChild(t);
setTimeout(function(){t.classList.add('hide');setTimeout(function(){t.remove()},600)},6000)};
</script>

<script>
(function(){var b=document.getElementById('ciBtn'),p=document.getElementById('ciPanel');if(!b||!p)return;b.onclick=function(){p.style.display=(p.style.display==='none')?'block':'none';};})();
</script>
<script>
(function(){var S=["g01-star-forge","g02-lava-obby","g03-egg-hatch","g04-factory","g05-tower-defense","g06-pizza-sim","g07-prison-escape","g08-arena-pvp","g09-race","g10-lucky-chests"],sp=0,ea=0;
S.forEach(function(s){try{var m=JSON.parse(localStorage.getItem('drm-money-'+s)||'{}');sp+=+m.sp||0;ea+=+m.ea||0}catch(e){}});
var ad=sp*0.0035,ed=ea*0.0038;
document.getElementById('portfolio-money').textContent='Реклама: '+sp+' R$ ('+ad.toFixed(2)+'$) · Earned: '+ea+' Robux ('+ed.toFixed(2)+'$) · ROI: '+(ad>0?(ed/ad).toFixed(2)+'x':'—');
var k=document.getElementById('kpi-roi'); if(k) k.textContent=(ad>0?(ed/ad).toFixed(2)+'x':'—');})();
(function(){var f=document.getElementById('filter'),chips=document.querySelectorAll('.chip');if(!f)return;var cur='all';
function apply(){var q=f.value.toLowerCase();document.querySelectorAll('.card').forEach(function(c){var ok=true;
if(cur==='p0')ok=(+c.getAttribute('data-p0'))>0;else if(cur==='cifail')ok=c.getAttribute('data-ci')==='failure';else if(cur==='notgo')ok=c.getAttribute('data-pub')!=='GO';
if(q)ok=ok&&c.textContent.toLowerCase().indexOf(q)>=0;c.style.display=ok?'':'none'})}
chips.forEach(function(ch){ch.onclick=function(){chips.forEach(function(x){x.classList.remove('on')});ch.classList.add('on');cur=ch.getAttribute('data-f');apply()}});
f.oninput=apply})();
</script>
<script>
(function(){var sel=document.getElementById('sortSel'),grid=document.querySelector('.grid');if(!sel||!grid)return;
function rank(c){var r=(+c.getAttribute('data-p0'))*100000;if(c.getAttribute('data-ci')==='failure')r-=10000;if(c.getAttribute('data-pub')==='NO-GO')r-=1000;return r}
function apply(){var cs=Array.prototype.slice.call(grid.querySelectorAll('.card')),m=sel.value;
if(m==='name')cs.sort(function(a,b){return (a.getAttribute('data-slug')||'').localeCompare(b.getAttribute('data-slug')||'')});
else if(m==='date')cs.sort(function(a,b){return (b.getAttribute('data-date')||'').localeCompare(a.getAttribute('data-date')||'')});
else cs.sort(function(a,b){return rank(b)-rank(a)});
cs.forEach(function(c){grid.appendChild(c)})}
sel.onchange=apply;apply()})();
(function(){document.querySelectorAll('.pubck-info').forEach(function(el){var s=el.getAttribute('data-slug'),t=el.getAttribute('data-total');
try{var st=JSON.parse(localStorage.getItem('drm-pub-'+s)||'[]');el.textContent='чек-лист: '+st.length+'/'+(t||'?')}catch(e){el.textContent='чек-лист: —'}})})();
</script>
<script>
(function(){var sd=document.getElementById('srvDot');if(!sd)return;
if(location.protocol==='http:'){sd.setAttribute('data-tip','сервер '+location.host+' · проверяю /ping...');
fetch('/ping').then(function(r){return r.json()}).then(function(d){sd.classList.add(d.ok?'ok':'err');sd.setAttribute('data-tip','сервер '+location.host+' · build '+(d.build||'?')+(d.ok?' · OK':' · ошибка')+(d.rbx===false?' · СТАРЫЙ сервер без /rbx — перезапусти start.bat':''));if(d.rbx===false)sd.classList.remove('ok');if(d.remote&&d.build&&d.remote!==d.build&&window.drmToast)window.drmToast('на origin/main уже коммит '+d.remote+' (локально build '+d.build+') — нажми 🔄 Обновить','err')}).catch(function(){sd.classList.add('err');sd.setAttribute('data-tip','сервер '+location.host+' · нет ответа')})}
else{sd.setAttribute('data-tip','file:// — запусти start.bat в корне репо: панель откроется на http://127.0.0.1:8377/')}})();
</script>
<script>
(function(){var KEY='drm-autoref',b=document.getElementById('autoBtn'),on=true,timer=null;
try{if(localStorage.getItem(KEY)==='0')on=false}catch(e){}
function paint(){if(b)b.textContent=on?'⏱ авто вкл':'⏱ авто выкл'}
function tick(){if(location.protocol!=='http:'||document.hidden)return;
fetch('/update').then(function(r){return r.json()}).then(function(d){if(d.busy)return;
if(d.updated){fetch('/regen').then(function(){location.reload()});return}
var sd=document.getElementById('srvDot');if(sd)sd.setAttribute('data-tip','сервер '+location.host+' · build '+(d.new||'?')+' · OK · автопроверка каждые 120с')}).catch(function(){})}
function arm(){if(timer)clearInterval(timer);timer=null;if(on)timer=setInterval(tick,120000)}
if(b)b.onclick=function(){on=!on;try{localStorage.setItem(KEY,on?'1':'0')}catch(e){}paint();arm()};
paint();arm()})();
</script>
<script>
(function(){var b=document.getElementById('updBtn'),n=document.getElementById('updNote');if(!b)return;
var label=b.textContent;
function note(t){window.drmToast(t)}
function setBtn(t){b.textContent=t}
b.onclick=function(){b.disabled=true;setBtn('🔄 проверяю...');note('git fetch + pull --ff-only...');
var ac=(typeof AbortController!=='undefined')?new AbortController():null;
var opt=ac?{signal:ac.signal}:{};
if(ac)setTimeout(function(){try{ac.abort()}catch(e){}},180000);
fetch('/update',opt).then(function(r){if(!r.ok)throw new Error('HTTP '+r.status);return r.json()}).then(function(d){if(d.busy){note('обновление уже выполняется — подожди…');setBtn(label);b.disabled=false;return}
if(d.updated){setBtn('🔄 '+d.old+' → '+d.new);note('обновлено, перегенерирую панель...');
fetch('/regen').then(function(){location.reload()});return}
setBtn(label);b.setAttribute('data-tip','уже свежая версия, build '+(d.new||'?')+(d.log?(' · '+d.log.split('\n').pop()):''));
b.disabled=false
}).catch(function(e){setBtn(label);b.setAttribute('data-tip','ошибка: '+e.message+' · открыто: '+location.href+' — если это file://, запусти start.bat и открой http://127.0.0.1:8377/');note('ошибка обновления — см. тултип кнопки');b.disabled=false})}})();
</script>
<script>
document.addEventListener('click',function(e){var t=e.target;document.querySelectorAll('.pin').forEach(function(x){if(x!==t&&!(x.contains&&x.contains(t)))x.classList.remove('pin')})});
document.addEventListener('keydown',function(e){if(e.key==='Escape')document.querySelectorAll('.pin').forEach(function(x){x.classList.remove('pin')})});
function pin(b){document.querySelectorAll('.pin').forEach(function(x){x.classList.remove('pin')});b.classList.add('pin')}
(function(){var bs=document.querySelectorAll('.pub-btn'),n=document.getElementById('updNote');if(!bs.length)return;
bs.forEach(function(b){b.onclick=function(){var g=b.getAttribute('data-slug'),op=b.getAttribute('data-op'),old=b.textContent;b.setAttribute('data-tip','Open Cloud '+op+' ('+g+') — ТОЛЬКО по клику; нужен ROBLOX_CLOUD_KEY в env сервера (иначе подсказка, ничего не выполнится)');
b.disabled=true;b.textContent=(op==='publish'?'публикую...':'снимаю...');
fetch('/publish?g='+g+'&op='+op).then(function(r){return r.json()}).then(function(d){
b.disabled=false;b.textContent=old;b.setAttribute('data-tip',(op==='publish'?'Публикация ':'Снятие публикации ')+g+': '+(d.ok?'OK':(d.error||'ошибка'))+(d.out?(' — '+d.out.split('\n').pop()):''));pin(b);window.drmToast((op==='publish'?'Публикация ':'Снятие ')+g+': '+(d.ok?'OK':'ОШИБКА'),d.ok?'ok':'err');
})
.catch(function(e){b.disabled=false;b.textContent=old;b.setAttribute('data-tip','ошибка: '+e.message+' — нужен сервер (start.bat)');pin(b)})}})})();
(function(){var b=document.getElementById('qaBtn'),n=document.getElementById('updNote');if(!b)return;
b.setAttribute('data-tip','QA всех 10 веток: lua_check (баланс скобок) + secret-scan + структура репо — sh tools/qa-all.sh, ~10-30с. Результат клика — в этом тултипе (наведи на кнопку).');
b.onclick=function(){b.disabled=true;b.textContent='QA...';
fetch('/qa').then(function(r){return r.json()}).then(function(d){b.disabled=false;b.textContent='QA';b.setAttribute('data-tip','QA: '+(d.ok?'OK, все ветки зелёные':(d.error||'ошибки'))+(d.out?(' — '+d.out.split('\n').pop()):''));window.drmToast('QA: '+(d.ok?'OK, все ветки зелёные':'ОШИБКИ'),d.ok?'ok':'err');
})
.catch(function(e){b.disabled=false;b.textContent='QA';b.setAttribute('data-tip','ошибка: '+e.message+' — нужен сервер (start.bat)')})}})();
</script>
<script>
(function(){var tm=document.getElementById('mktBtn'),tg=document.getElementById('tabGames'),ts=document.getElementById('setBtn');if(!tm)return;
function show(id){['Games','Mkt','Set'].forEach(function(n){var v=document.getElementById('view'+n);if(v)v.style.display=(n===id)?'block':'none'});[['tabGames','Games'],['mktBtn','Mkt'],['setBtn','Set']].forEach(function(p){var b=document.getElementById(p[0]);if(b)b.classList.toggle('on',p[1]===id)});if(id==='Mkt'){loadSorts();sampleLoop()}}
tm.onclick=function(){show(document.getElementById('viewMkt').style.display==='none'?'Mkt':'Games')};
if(tg)tg.onclick=function(){show('Games')};
if(ts)ts.onclick=function(){show('Set')};
document.querySelectorAll('.skin').forEach(function(s){s.onclick=function(){if(window.drmSetSkin)window.drmSetSkin(s.getAttribute('data-skin'))}});
var SESS='';var tmpl='xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx';for(var i=0;i<36;i++){var c=tmpl[i];SESS+=(c==='x'?(Math.random()*16|0).toString(16):(c==='y'?(Math.random()*16&0x3|0x8).toString(16):c))}
function rbx(h,u){return fetch('/rbx?h='+h+'&u='+encodeURIComponent(u)).then(function(r){return r.text().then(function(t){var d;try{d=JSON.parse(t)}catch(e){d={}}if(r.status===404)throw new Error('HTTP 404: на сервере нет /rbx — перезапусти start.bat (нужен новый serve.py)');if(!r.ok)throw new Error('HTTP '+r.status+(d.error?' — '+d.error:''));return d})})}
function fmt(n){n=+n||0;if(n>=1e9)return (n/1e9).toFixed(2)+'B';if(n>=1e6)return (n/1e6).toFixed(1)+'M';if(n>=1e3)return (n/1e3).toFixed(1)+'K';return ''+n}
function esc(x){return String(x).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;')}
function loadSorts(){var sel=document.getElementById('mktSort'),note=document.getElementById('mktNote');
if(!sel||!note)return;
if(sel.options.length)return;
if(location.protocol!=='http:'){note.textContent='нужен сервер (start.bat) — /rbx прокси к публичным API Roblox';return}
note.textContent='загружаю списки Roblox...';
rbx('explore','v1/get-sorts?sessionId='+SESS).then(function(d){var all=(d.sorts||[]).concat((d.header&&d.header.sorts)||[]);
var list=all.filter(function(s){return s.sortId&&s.contentType==='Games'});
if(!list.length)list=all.filter(function(s){return s.sortId&&s.sortId.indexOf('filters')!==0});
if(!list.length){note.textContent='списков: 0 (ключи ответа: '+Object.keys(d).join(',')+') — нажми «🔄 загрузить топ» ещё раз';return}
list.slice(0,40).forEach(function(s){var o=document.createElement('option');o.value=s.sortId;o.textContent=s.sortDisplayName||s.sortId;sel.appendChild(o)});
note.textContent='списков: '+list.length+' — грузим «'+(list[0].sortDisplayName||list[0].sortId)+'»...';
sel.selectedIndex=0;loadTop()}).catch(function(e){note.textContent='ошибка get-sorts: '+e.message+' — нажми «🔄 загрузить топ» ещё раз'})}
function loadTop(){var sel=document.getElementById('mktSort'),note=document.getElementById('mktNote');
if(location.protocol!=='http:'){note.textContent='нужен сервер (start.bat)';return}
if(!sel.value){note.textContent='сначала выбери список';return}
note.textContent='топ по «'+sel.options[sel.selectedIndex].text+'»...';
rbx('explore','v1/get-sort-content?sessionId='+SESS+'&sortId='+encodeURIComponent(sel.value)+'&limit=40').then(function(d){
var raw=d.games||d.content||d.gameList||d.sortGames||[];if(raw.length&&raw[0].game)raw=raw.map(function(x){return x.game});
var games=raw.slice(0,40);var ids=games.map(function(g){return g.universeId}).filter(function(x){return x});
note.textContent='игр: '+games.length+' — тяну визиты/онлайн...';
rbx('games','v1/games?universeIds='+ids.join(',')).then(function(g){var det={};(g.data||[]).forEach(function(x){det[x.id]=x});render(games,det);note.textContent='готово: '+games.length+' игр · '+new Date().toLocaleTimeString()}).catch(function(){render(games,{});note.textContent='готово (без визитов): '+games.length+' игр'})}).catch(function(e){note.textContent='ошибка sort-content: '+e.message})}
function render(games,det){var tb=document.getElementById('mktTable'),gn=document.getElementById('mktGenres');
var rows=games.map(function(g){var d=det[g.universeId]||{};var up=+g.totalUpVotes||0,dn=+g.totalDownVotes||0;
return {name:g.name,pid:g.rootPlaceId,g:g.genreL1||d.genre||'?',ccu:+g.playerCount||+d.playing||0,visits:+d.visits||0,fav:+d.favoritedCount||0,pr:(up+dn>0?Math.round(100*up/(up+dn)):null)}});
rows.sort(function(a,b){return b.ccu-a.ccu});
var h='<table><tr><td><b>игра</b></td><td>жанр</td><td>онлайн</td><td>визиты всего</td><td>фавориты</td><td>рейтинг</td></tr>';
rows.forEach(function(r){h+='<tr><td><a href="https://www.roblox.com/games/'+r.pid+'" target="_blank" rel="noopener">'+esc(r.name)+'</a></td><td>'+esc(r.g)+'</td><td>'+fmt(r.ccu)+'</td><td>'+fmt(r.visits)+'</td><td>'+fmt(r.fav)+'</td><td>'+(r.pr===null?'—':r.pr+'%')+'</td></tr>'});
h+='</table>';tb.innerHTML=h;
var agg={};rows.forEach(function(r){var a=agg[r.g]||(agg[r.g]={ccu:0,visits:0,n:0});a.ccu+=r.ccu;a.visits+=r.visits;a.n++});
var arr=Object.keys(agg).map(function(k){return {g:k,ccu:agg[k].ccu,visits:agg[k].visits,n:agg[k].n}}).sort(function(a,b){return b.ccu-a.ccu});
var mx=arr.length?arr[0].ccu:1;
gn.innerHTML=arr.map(function(a){return '<div class="gbar"><span class="gl" title="'+esc(a.g)+'">'+esc(a.g)+'</span><span class="gt"><span class="gf" style="width:'+Math.max(2,Math.round(100*a.ccu/mx))+'%"></span></span><span class="gv">CCU '+fmt(a.ccu)+' · визиты '+fmt(a.visits)+' · игр '+a.n+'</span></div>'}).join('')}
var sampled=false;
function sampleLoop(){if(sampled||location.protocol!=='http:')return;sampled=true;
function one(){var sel=document.getElementById('mktSort');var sid=(sel&&sel.value)||'top-trending';
rbx('explore','v1/get-sort-content?sessionId='+SESS+'&sortId='+encodeURIComponent(sid)+'&limit=30').then(function(d){var raw=d.games||d.content||[];if(raw.length&&raw[0].game)raw=raw.map(function(x){return x.game});store(raw.reduce(function(s,g){return s+(+g.playerCount||0)},0))}).catch(function(){})}
function store(ccu){try{var k='drm-ccu-hist',h=JSON.parse(localStorage.getItem(k)||'[]');h.push([Date.now(),ccu]);h=h.filter(function(x){return x[0]>Date.now()-7*86400000});localStorage.setItem(k,JSON.stringify(h));paintCcu(h)}catch(e){}}
function st(a){if(!a.length)return '—';var m=a.map(function(x){return x[1]});return 'min '+fmt(Math.min.apply(null,m))+' · max '+fmt(Math.max.apply(null,m))+' · avg '+fmt(Math.round(m.reduce(function(s,v){return s+v},0)/m.length))}
function paintCcu(h){var el=document.getElementById('mktCcu');if(!el||!h.length)return;var now=Date.now();
var d1=h.filter(function(x){return x[0]>now-86400000});
var w=260,hh=40,mx=Math.max.apply(null,h.map(function(x){return x[1]}))||1;
var pts=h.map(function(x,i){return (i/(h.length-1)*w).toFixed(1)+','+(hh-2-(x[1]/mx*(hh-4))).toFixed(1)}).join(' ');
el.innerHTML='Σ CCU топа: сейчас <b>'+fmt(h[h.length-1][1])+'</b> · за 24ч: '+st(d1)+' · за 7д: '+st(h)+' <svg width="'+w+'" height="'+hh+'" viewBox="0 0 '+w+' '+hh+'"><polyline points="'+pts+'" fill="none" stroke="var(--accent)" stroke-width="2"/></svg>'}
try{paintCcu(JSON.parse(localStorage.getItem('drm-ccu-hist')||'[]'))}catch(e){}
one();setInterval(one,60000)}
document.getElementById('mktLoad').onclick=function(){var sel=document.getElementById('mktSort');if(!sel.options.length){loadSorts()}else{loadTop()}}})();
</script>
<div id="gmodal" class="gmodal"><div class="gmodal-box"><span id="gmodalX">✕</span><div id="gmodalBody"></div></div></div>
<script>
(function(){var ov=document.getElementById('gmodal'),body=document.getElementById('gmodalBody'),x=document.getElementById('gmodalX');if(!ov||!body)return;var t=null;
function open(c){var d=c.querySelector('.gdata');if(!d)return;body.innerHTML=d.innerHTML;ov.style.display='flex'}
function close(){ov.style.display='none';if(t){clearTimeout(t);t=null}}
if(x)x.onclick=close;
ov.onclick=function(e){if(e.target===ov)close()};
document.addEventListener('keydown',function(e){if(e.key==='Escape')close()});
document.querySelectorAll('.card').forEach(function(c){var n=c.querySelector('.gname');if(!n)return;
n.onmouseenter=function(){if(t)clearTimeout(t);t=setTimeout(function(){open(c)},200)};
n.onmouseleave=function(){if(t)clearTimeout(t)};
n.onclick=function(){open(c)}})})();
</script>
<script>
(function(){var b=document.getElementById('buildBtn'),h=document.getElementById('buildHist');if(!b||!h)return;
b.onclick=function(e){e.stopPropagation();h.classList.toggle('open')};
document.addEventListener('click',function(e){if(!h.contains(e.target))h.classList.remove('open')})})();
</script>
<div id="toasts"></div>
</body>
</html>
HTML

# per-game страницы: game-<slug>.html (LB, meta, чек-лист, деньги/ROI)
MAINPAGE=$(basename "$OUT")
while IFS='|' read -r gslug gname ggenre; do
  [ -n "$gslug" ] || continue
  gbr="vibe/$gslug-adb8c0"
  gci=$(ci_of "$gslug"); [ -n "$gci" ] || gci="—"
  gpr=$(pr_of "$gslug"); [ -n "$gpr" ] || gpr="—"
  gsy=$(sync_of "$gslug")
  gpubmd=$(pub_of "$gslug")
  gpubfull=$(pubmd_of "$gslug")
  gcheck_html=$(printf '%s\n' "$gpubfull" | sed -n 's/^## \([0-9][0-9]*\)\.[ \t]*\(.*\)$/\1|\2/p' | sed 's/[`*<>]//g' | awk -F'|' '{printf "<li><label><input type=\"checkbox\" class=\"pubck\" data-n=\"%s\"> <b>%s.</b> %s</label></li>\n", $1, $1, $2}')
  gcheck_n=$(printf '%s\n' "$gcheck_html" | grep -c '<li>' || true)
  [ -n "$gcheck_html" ] || gcheck_html='<li>в PUBLISH.md нет секций вида «## N.» — см. файл целиком по кнопке ниже</li>' 
  if [ "$gci" = "—" ]; then
    if [ -n "$gpubmd" ]; then gpub="GO?"; else gpub="—"; fi
  elif [ "$gci" = "failure" ] || [ -z "$gpubmd" ]; then gpub="NO-GO"
  else gpub="GO"; fi
  glb="— (нужен ROBLOX_CLOUD_KEY + ROBLOX_UNIVERSE_MAP в env)"
  gmeta="— (нужен ROBLOX_CLOUD_KEY + ROBLOX_UNIVERSE_MAP в env)"
  if [ -n "$ROBLOX_CLOUD_KEY" ] && [ -f tools/opencloud.sh ]; then
    glb=$(sh tools/opencloud.sh lb "$gslug" 10 2>/dev/null | awk '{printf "%s. userId %s — %s<br>", $1, $2, $3}')
    [ -n "$glb" ] || glb="пусто"
    gmeta=$(sh tools/opencloud.sh stats "$gslug" 2>/dev/null | head -1)
    [ -n "$gmeta" ] || gmeta="пока нет данных (игра пишет meta раз в 60с)"
  fi
  gab="— (нужен ROBLOX_CLOUD_KEY + ROBLOX_UNIVERSE_MAP; ab_buys_* пишет сама игра)"
  gver="—"
  if [ -n "$ROBLOX_CLOUD_KEY" ] && [ -f tools/opencloud.sh ]; then
    raw=$(sh tools/opencloud.sh stats "$gslug" 2>/dev/null | head -1)
    gab=$(printf '%s\n' "$raw" | tr ' ' '\n' | awk -F= '/^ab_buys_/ {v[$1]=$2+0; s+=$2} END {if (s>0) {for (k in v) printf "%s — %d (%.0f%%)<br>", substr(k,9), v[k], 100*v[k]/s}} else print "пока нет покупок"}')
    [ -n "$gab" ] || gab="пока нет покупок"
    gver=$(sh tools/opencloud.sh ver "$gslug" 2>/dev/null | head -1)
    [ -n "$gver" ] || gver="— (нет place id в ROBLOX_PLACE_MAP)"
  fi
  ghist="[]"
  bdir=${DRM_BACKUP_DIR:-$(dirname "$ROOT")/backups}
  if [ -d "$bdir" ]; then
    ghist=$(python3 -c '
import sys, os, json, glob
bdir, slug = sys.argv[1], sys.argv[2]
pts = []
files = glob.glob(os.path.join(bdir, "*", slug + "-*.json")) + glob.glob(os.path.join(bdir, slug + "-*.json"))
for f in sorted(files)[-30:]:
    try:
        d = json.load(open(f, encoding="utf-8"))
        m = d.get("meta", {})
        v = m.get("value", m) if isinstance(m, dict) else {}
        if isinstance(v, dict) and "ts" in v:
            pts.append([v["ts"], v.get("joins", 0), v.get("coins_online", 0), v.get("flags", 0)])
    except Exception:
        pass
print(json.dumps(pts))
' "$bdir" "$gslug" 2>/dev/null)
    [ -n "$ghist" ] || ghist="[]"
  fi
  gpage="game-$gslug.html"
  cat > "$gpage" <<HTML2
<!DOCTYPE html>
<html lang="ru" data-theme="dark" data-skin="ref">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>$gslug — $gname</title>
<style>
:root,[data-theme="light"]{--bg:#f3f4f6;--fg:#111827;--card:#fff;--muted:#6b7280;--accent:#2563eb;--accent2:#8b5cf6;--border:#e5e7eb}
[data-skin="neon"]{--bg:#07090f;--card:#0e1220;--fg:#e8ecf5;--muted:#8b93a7;--accent:#22d3ee;--accent2:#a78bfa;--border:#1c2336}
*{box-sizing:border-box} body{margin:0;background:var(--bg);color:var(--fg);font-family:system-ui,Segoe UI,sans-serif;display:flex;flex-direction:column;min-height:100vh}
[data-skin="neon"] body{background-color:var(--bg);background-image:radial-gradient(1100px 520px at 75% -12%,rgba(167,139,250,.22),transparent),radial-gradient(850px 420px at 8% -10%,rgba(34,211,238,.18),transparent),radial-gradient(900px 500px at 50% 115%,rgba(34,211,238,.08),transparent),linear-gradient(rgba(34,211,238,.05) 1px,transparent 1px),linear-gradient(90deg,rgba(34,211,238,.05) 1px,transparent 1px);background-size:auto,auto,auto,44px 44px,44px 44px}
#viewGames,#viewMkt,#viewSet{flex:1 0 auto;width:100%}
#toasts{position:fixed;right:16px;bottom:16px;z-index:200;display:flex;flex-direction:column;gap:8px;max-width:min(380px,90vw)}
.toast{background:#111827;color:#f9fafb;border-left:4px solid var(--accent);border-radius:8px;padding:10px 14px;font-size:13px;line-height:1.4;box-shadow:0 6px 18px rgba(0,0,0,.35);opacity:1;transform:translateY(0);transition:opacity .5s ease,transform .5s ease;overflow-wrap:anywhere}
.toast.err{border-left-color:#dc2626}.toast.ok{border-left-color:#16a34a}
.toast.hide{opacity:0;transform:translateY(10px)}
#mktTable,#ciPanel{overflow-x:auto}
@media (max-width:860px){header{flex-wrap:wrap;gap:8px;padding:12px 16px}h1{font-size:17px}header>div:last-child{flex-wrap:wrap;gap:6px}#updNote{display:none}
.kpis{padding:12px 16px;gap:8px}.kpi{min-width:0;flex:1 1 30%;padding:10px 12px}.kpi b{font-size:18px}
.grid{grid-template-columns:1fr;padding:0 16px 16px}section.manual{margin:0 16px 16px;padding:12px 14px}
.gbar .gl{width:110px}.gbar .gv{width:150px;font-size:11px}footer{padding:8px 16px;font-size:11px}
.gmodal-box{width:96%;padding:14px 16px}}
[data-skin="neon"] header{background:rgba(14,18,32,.85);backdrop-filter:blur(10px)}
[data-skin="neon"] .logo{background:linear-gradient(90deg,#22d3ee,#a78bfa);-webkit-background-clip:text;background-clip:text;color:transparent}
[data-skin="neon"] .kpi{border-radius:14px;box-shadow:0 0 24px rgba(34,211,238,.06)}
[data-skin="neon"] .kpi b{background:linear-gradient(90deg,#22d3ee,#a78bfa);-webkit-background-clip:text;background-clip:text;color:transparent}
[data-skin="neon"] .card{border-radius:14px;transition:transform .15s,border-color .15s,box-shadow .15s}
[data-skin="neon"] .card:hover{transform:translateY(-2px);border-color:var(--accent);box-shadow:0 0 24px rgba(34,211,238,.12)}
[data-skin="neon"] .btn{background:linear-gradient(90deg,#22d3ee,#a78bfa);color:#06121a;font-weight:600}
[data-skin="neon"] .gbar .gt{background:#141a2c}
[data-skin="neon"] .gbar .gf{background:linear-gradient(90deg,#22d3ee,#a78bfa)}
.dot{box-shadow:0 0 8px currentColor}
#tabGames,#mktBtn{border-radius:20px}
#mktBtn.on,#tabGames.on{background:linear-gradient(90deg,#22d3ee,#a78bfa);color:#06121a;border-color:transparent;font-weight:600}
[data-skin="neon"] header{box-shadow:0 0 34px rgba(34,211,238,.10);border-bottom:1px solid rgba(34,211,238,.22)}
[data-skin="neon"] .logo{font-size:22px;filter:drop-shadow(0 0 14px rgba(34,211,238,.5))}
[data-skin="neon"] .kpi{border:1px solid rgba(34,211,238,.22);box-shadow:0 0 30px rgba(34,211,238,.10)}
[data-skin="neon"] .kpi b{font-size:26px}
[data-skin="neon"] .kpi span{text-transform:uppercase;letter-spacing:.07em;font-size:10.5px}
[data-skin="neon"] .card{border:1px solid rgba(34,211,238,.16);box-shadow:0 0 20px rgba(34,211,238,.05)}
[data-skin="neon"] .card:hover{border-color:var(--accent);box-shadow:0 0 34px rgba(34,211,238,.22)}
[data-skin="neon"] #tabGames,[data-skin="neon"] #mktBtn{padding:7px 16px;border-color:rgba(34,211,238,.3)}
[data-skin="neon"] #mktBtn.on,[data-skin="neon"] #tabGames.on{box-shadow:0 0 16px rgba(34,211,238,.45)}
[data-skin="neon"] header button{border-color:rgba(34,211,238,.25)}
[data-skin="neon"] header button:hover{border-color:var(--accent);color:var(--accent);box-shadow:0 0 12px rgba(34,211,238,.25)}
[data-skin="neon"] .btn{box-shadow:0 0 14px rgba(34,211,238,.25)}
[data-skin="neon"] .btn:hover{box-shadow:0 0 24px rgba(34,211,238,.5)}
[data-skin="neon"] .pub-btn{border-color:rgba(34,211,238,.3);background:rgba(34,211,238,.06)}
[data-skin="neon"] section.manual{border:1px solid rgba(34,211,238,.16);box-shadow:0 0 20px rgba(34,211,238,.05)}
[data-skin="neon"] footer{background:rgba(14,18,32,.9);border-top:1px solid rgba(34,211,238,.22)}
[data-skin="neon"] ::-webkit-scrollbar{width:10px;height:10px}
[data-skin="neon"] ::-webkit-scrollbar-thumb{background:#1c2336;border-radius:6px}
[data-skin="neon"] ::-webkit-scrollbar-thumb:hover{background:#22d3ee}
[data-skin="neon"] .gmodal-box{border:1px solid rgba(34,211,238,.3);box-shadow:0 0 60px rgba(34,211,238,.25)}
[data-skin="neon"] a{color:var(--accent)}
[data-skin="neon"] .toast{box-shadow:0 8px 30px rgba(0,0,0,.6),0 0 18px rgba(34,211,238,.15)}
[data-skin="neon"]{color-scheme:dark}
.tabs{display:inline-flex;gap:3px;background:rgba(10,14,24,.75);border:1px solid rgba(34,211,238,.22);border-radius:22px;padding:3px}
[data-skin="neon"] #tabGames,[data-skin="neon"] #mktBtn{border-color:transparent;background:transparent}
[data-skin="neon"] .kpi,[data-skin="neon"] .card,[data-skin="neon"] section.manual{border:1px solid transparent;background:linear-gradient(var(--card),var(--card)) padding-box,linear-gradient(135deg,rgba(34,211,238,.5),rgba(167,139,250,.5)) border-box}
[data-skin="neon"] .card{border-radius:16px}
[data-skin="neon"] .card:hover{background:linear-gradient(var(--card),var(--card)) padding-box,linear-gradient(135deg,#22d3ee,#a78bfa) border-box}
[data-skin="neon"] .logo{font-weight:700}
[data-skin="neon"] .kpi b{font-weight:700}
[data-skin="neon"] .card-top b{font-size:14px}
[data-skin="neon"] .genre{background:rgba(34,211,238,.12);border-radius:20px;padding:2px 10px;color:var(--accent)}
[data-skin="neon"] .row{color:var(--muted)}
[data-skin="neon"] .row b{color:var(--fg)}
[data-skin="neon"] th{color:var(--muted);text-transform:uppercase;font-size:10.5px;letter-spacing:.06em}
[data-skin="neon"] code{background:rgba(34,211,238,.08);color:var(--accent)}
#setBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:20px;padding:6px 12px;cursor:pointer;font-size:13px}
#tabGames,#mktBtn,#setBtn{border-radius:20px}
[data-skin="neon"] #tabGames,[data-skin="neon"] #mktBtn,[data-skin="neon"] #setBtn{border-color:transparent;background:transparent;padding:7px 16px}
.skins{display:flex;gap:10px;flex-wrap:wrap}
.skin{display:flex;flex-direction:column;gap:4px;align-items:flex-start;border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:12px;padding:10px 14px;cursor:pointer;font:inherit;min-width:160px;text-align:left}
.skin small{color:var(--muted)}
.skin.on{border-color:var(--accent);box-shadow:0 0 14px rgba(34,211,238,.25)}
.sw{width:100%;height:34px;border-radius:8px;display:block;border:1px solid var(--border)}
.sw-neon{background:radial-gradient(90px 34px at 70% 0,rgba(167,139,250,.55),transparent),radial-gradient(90px 34px at 8% 0,rgba(34,211,238,.55),transparent),#07090f}
.sw-ref{background:linear-gradient(135deg,#121212 52%,#0b2437 52% 70%,#00bfff 70% 88%,#7cfc00 88%)}
.sw-light{background:linear-gradient(180deg,#ffffff,#eff4ff)}
.sw-compact{background:repeating-linear-gradient(0deg,#101a2e 0 6px,#0b1220 6px 12px)}
[data-skin="light"] .kpi,[data-skin="light"] .card,[data-skin="light"] section.manual{border-radius:16px;box-shadow:0 1px 3px rgba(15,23,42,.08)}
[data-skin="light"] .card:hover{box-shadow:0 6px 18px rgba(15,23,42,.12)}
[data-skin="light"] .tabs{background:#eff4ff;border:0;padding:4px;border-radius:12px}
[data-skin="light"] #tabGames,[data-skin="light"] #mktBtn,[data-skin="light"] #setBtn{border-radius:9px;padding:6px 16px}
[data-skin="light"] .btn{border-radius:9px;box-shadow:none}
[data-skin="compact"]{--bg:#0b1220;--card:#101a2e;--fg:#dbe4f3;--muted:#7c8aa5;--accent:#38bdf8;--accent2:#38bdf8;--border:#1d2c47;color-scheme:dark}
[data-skin="compact"] body{font-family:"Cascadia Code",Consolas,monospace;font-size:13px;background:var(--bg)}
[data-skin="compact"] header{padding:10px 18px}
[data-skin="compact"] .logo{font-size:15px}
[data-skin="compact"] .kpis{display:grid;grid-template-columns:repeat(auto-fit,minmax(120px,1fr));gap:8px;padding:12px 18px}
[data-skin="compact"] .kpi{border-radius:8px;padding:8px 12px;box-shadow:none}
[data-skin="compact"] .kpi b{font-size:18px}
[data-skin="compact"] .kpi span{font-size:10px}
[data-skin="compact"] .grid{grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:10px;padding:0 18px 14px}
[data-skin="compact"] .card{border-radius:8px;padding:10px 12px;box-shadow:none;border-left:3px solid #4ade80}
[data-skin="compact"] .card.alert{border-left-color:#fb7185}
[data-skin="compact"] .card-top b{font-size:13px}
[data-skin="compact"] .genre{background:none;padding:0;font-size:10px}
[data-skin="compact"] .row{font-size:11px}
[data-skin="compact"] .btn{border-radius:5px;padding:3px 9px;font-size:11px;box-shadow:none}
[data-skin="compact"] section.manual{margin:0 18px 14px;border-radius:8px;padding:12px 14px}
[data-skin="compact"] .tabs{border-radius:8px;padding:2px}
[data-skin="compact"] #tabGames,[data-skin="compact"] #mktBtn,[data-skin="compact"] #setBtn{border-radius:6px;padding:4px 10px}
[data-skin="compact"] h2{font-size:13px}
[data-skin="compact"] footer{font-size:10.5px;padding:6px 18px}
header{position:sticky;top:0;z-index:40;display:flex;justify-content:space-between;align-items:center;padding:14px 22px;background:var(--card);border-bottom:1px solid var(--border)}
h1{font-size:18px;margin:0} .muted{color:var(--muted);font-size:13px}
main{padding:18px 22px;max-width:860px}
.card{background:var(--card);border:1px solid var(--border);border-radius:12px;padding:14px 16px;margin-bottom:14px}
.card h2{font-size:15px;margin:0 0 8px}
.row{display:flex;gap:14px;flex-wrap:wrap;font-size:13px}
.btn{display:inline-block;background:var(--accent);color:#fff;text-decoration:none;border-radius:8px;padding:5px 10px;font-size:12px}
input{background:var(--bg);color:var(--fg);border:1px solid var(--border);border-radius:6px;padding:5px 8px;width:130px}
#themeBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer}
#updBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#qaBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#ciBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#updNote{max-width:340px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;display:inline-block;vertical-align:middle}
[data-tip]{position:relative}
[data-tip]:hover::after,[data-tip].pin::after{content:attr(data-tip);position:absolute;top:calc(100% + 8px);left:50%;transform:translateX(-50%);background:#111827;color:#f9fafb;padding:8px 10px;border-radius:8px;font-size:12px;line-height:1.45;max-width:320px;width:max-content;white-space:normal;text-align:left;z-index:60;box-shadow:0 4px 14px rgba(0,0,0,.3);pointer-events:none}
.srvdot{width:10px;height:10px;border-radius:50%;background:#9ca3af;display:inline-block;flex:none}
.srvdot.ok{background:#16a34a}.srvdot.err{background:#dc2626}
#autoBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#mktBtn{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
#tabGames{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:8px;padding:6px 12px;cursor:pointer;font-size:13px}
.card.alert{border-color:#dc2626;animation:alertPulse 1.6s infinite}
@keyframes alertPulse{0%,100%{box-shadow:0 0 0 0 rgba(220,38,38,0)}50%{box-shadow:0 0 0 3px rgba(220,38,38,.5)}}
#ciBadge.pulse{animation:badgePulse 1.5s infinite}
@keyframes badgePulse{0%,100%{transform:scale(1)}50%{transform:scale(1.3)}}
.gmodal{display:none;position:fixed;inset:0;background:rgba(0,0,0,.45);z-index:100;align-items:center;justify-content:center}
.gmodal-box{background:var(--card);color:var(--fg);border:1px solid var(--border);border-radius:14px;max-width:640px;width:92%;max-height:80vh;overflow:auto;padding:18px 22px;position:relative}
#gmodalX{position:absolute;top:10px;right:12px;cursor:pointer;color:var(--muted);font-size:16px}
.gname{cursor:pointer}.gname:hover{color:var(--accent)}
h4{font-size:13px;margin:10px 0 4px}
.gbar{display:flex;align-items:center;gap:8px;margin:3px 0;font-size:12px}
.gbar .gl{width:150px;flex:none;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.gbar .gt{flex:1;background:var(--bg);border-radius:6px;height:14px;overflow:hidden}
.gbar .gf{display:block;height:100%;background:var(--accent)}
.gbar .gv{width:230px;flex:none;text-align:right;color:var(--muted)}
.chip{border:1px solid var(--border);background:var(--card);color:var(--fg);border-radius:20px;padding:4px 12px;cursor:pointer;font-size:12px}
.chip.on{background:var(--accent);color:#fff;border-color:var(--accent)}
.chips{display:inline-flex;gap:6px;flex-wrap:wrap;margin-left:8px;vertical-align:middle}
button{font:inherit}
.pub-btn{background:var(--bg);color:var(--fg);border:1px solid var(--border);white-space:nowrap}
.pub-btn:hover{border-color:var(--accent);color:var(--accent)}
.pub-btn:disabled{opacity:.6;cursor:wait}
li{font-size:13px;margin:3px 0}
@property --ng{syntax:"<angle>";initial-value:0deg;inherits:false}
[data-skin="neon"] body{animation:bgdrift 22s linear infinite}
@keyframes bgdrift{from{background-position:0 0,0 0,0 0,0 0,0 0}to{background-position:0 0,0 0,0 0,44px 44px,44px 44px}}
[data-skin="neon"] header{background:linear-gradient(180deg,rgba(15,19,34,.94),rgba(10,13,24,.9));box-shadow:0 0 44px rgba(34,211,238,.16),inset 0 -1px 0 rgba(34,211,238,.4)}
[data-skin="neon"] .logo{font-size:24px;font-weight:800;background:linear-gradient(90deg,#22d3ee,#a78bfa,#22d3ee);background-size:220% 100%;-webkit-background-clip:text;background-clip:text;color:transparent;filter:drop-shadow(0 0 16px rgba(34,211,238,.6));animation:ngflow 7s linear infinite}
@keyframes ngflow{to{background-position:220% 0}}
[data-skin="neon"] .tabs{border-color:rgba(34,211,238,.35);box-shadow:0 0 20px rgba(34,211,238,.18),inset 0 0 14px rgba(167,139,250,.1)}
[data-skin="neon"] #tabGames.on,[data-skin="neon"] #mktBtn.on,[data-skin="neon"] #setBtn.on{background:linear-gradient(90deg,#22d3ee,#a78bfa);color:#06121a;font-weight:700;box-shadow:0 0 20px rgba(34,211,238,.65),0 0 34px rgba(167,139,250,.35)}
[data-skin="neon"] header button{transition:box-shadow .15s,color .15s,border-color .15s}
[data-skin="neon"] header button:hover{color:var(--accent);border-color:var(--accent);box-shadow:0 0 18px rgba(34,211,238,.45)}
[data-skin="neon"] .kpi,[data-skin="neon"] .card,[data-skin="neon"] section.manual{border:1px solid transparent;background:linear-gradient(var(--card),var(--card)) padding-box,conic-gradient(from var(--ng),rgba(34,211,238,.65),rgba(167,139,250,.65),rgba(34,211,238,.65)) border-box;animation:ngspin 7s linear infinite}
@keyframes ngspin{to{--ng:360deg}}
[data-skin="neon"] .kpi b{font-size:30px;font-weight:800;background:linear-gradient(90deg,#22d3ee,#a78bfa);-webkit-background-clip:text;background-clip:text;color:transparent;filter:drop-shadow(0 0 12px rgba(34,211,238,.4))}
[data-skin="neon"] .card:hover{transform:translateY(-3px);box-shadow:0 0 44px rgba(34,211,238,.3),0 14px 34px rgba(0,0,0,.55)}
[data-skin="neon"] .card.alert{border:1px solid transparent;background:linear-gradient(var(--card),var(--card)) padding-box,conic-gradient(from var(--ng),rgba(248,113,113,.9),rgba(34,211,238,.5),rgba(248,113,113,.9)) border-box;animation:ngspin 3s linear infinite,alertPulse 1.6s infinite}
[data-skin="neon"] .btn{background:linear-gradient(90deg,#22d3ee,#a78bfa);background-size:160% 100%;color:#06121a;font-weight:700;box-shadow:0 0 18px rgba(34,211,238,.4),0 0 32px rgba(167,139,250,.22);transition:box-shadow .15s,background-position .25s}
[data-skin="neon"] .btn:hover{background-position:100% 0;box-shadow:0 0 30px rgba(34,211,238,.65),0 0 50px rgba(167,139,250,.35)}
[data-skin="neon"] .pub-btn{border:1px solid transparent;background:linear-gradient(var(--card),var(--card)) padding-box,linear-gradient(135deg,rgba(52,211,153,.8),rgba(34,211,238,.8)) border-box}
[data-skin="neon"] .pub-btn:hover{color:var(--fg);box-shadow:0 0 20px rgba(52,211,153,.4)}
[data-skin="neon"] .chip.on{background:linear-gradient(90deg,#22d3ee,#a78bfa);color:#06121a;border-color:transparent;font-weight:700;box-shadow:0 0 16px rgba(34,211,238,.55)}
[data-skin="neon"] .chip:hover{border-color:var(--accent);box-shadow:0 0 10px rgba(34,211,238,.25)}
[data-skin="neon"] .gbar .gt{background:#0a0f1c;box-shadow:inset 0 0 8px rgba(34,211,238,.12)}
[data-skin="neon"] .gbar .gf{background:linear-gradient(90deg,#22d3ee,#a78bfa);box-shadow:0 0 14px rgba(34,211,238,.65)}
[data-skin="neon"] footer{background:rgba(10,13,24,.94);box-shadow:0 -8px 34px rgba(34,211,238,.12),inset 0 1px 0 rgba(34,211,238,.4)}
[data-skin="neon"] h2{text-shadow:0 0 10px rgba(34,211,238,.25)}
[data-skin="neon"] td{border-bottom:1px solid rgba(34,211,238,.12)}
[data-skin="neon"] [data-tip]:hover::after,[data-skin="neon"] [data-tip].pin::after{background:#0b1120;color:#e8ecf5;border:1px solid rgba(34,211,238,.45);box-shadow:0 0 26px rgba(34,211,238,.3),0 6px 18px rgba(0,0,0,.6)}
[data-skin="neon"] .toast{background:rgba(13,18,32,.96);border:1px solid rgba(34,211,238,.3);border-left:4px solid var(--accent);box-shadow:0 10px 34px rgba(0,0,0,.65),0 0 24px rgba(34,211,238,.25)}
[data-skin="neon"] .toast.err{border-left-color:#f87171;box-shadow:0 10px 34px rgba(0,0,0,.65),0 0 24px rgba(248,113,113,.3)}
[data-skin="neon"] .toast.ok{border-left-color:#34d399;box-shadow:0 10px 34px rgba(0,0,0,.65),0 0 24px rgba(52,211,153,.3)}
[data-skin="neon"] .gmodal-box{border:1px solid rgba(34,211,238,.4);box-shadow:0 0 80px rgba(34,211,238,.3),0 0 140px rgba(167,139,250,.18)}
[data-skin="neon"] .skin.on{border-color:var(--accent);box-shadow:0 0 20px rgba(34,211,238,.45)}
[data-skin="neon"] .srvdot.ok{background:#34d399;box-shadow:0 0 10px #34d399}
[data-skin="neon"] .srvdot.err{background:#f87171;box-shadow:0 0 10px #f87171}
[data-skin="neon"] ::-webkit-scrollbar-thumb{background:linear-gradient(180deg,#22d3ee,#a78bfa);box-shadow:0 0 8px rgba(34,211,238,.5)}
[data-skin="neon"] a{text-shadow:0 0 8px rgba(34,211,238,.4)}
[data-skin="neon"] .buildhist{border:1px solid rgba(34,211,238,.35);box-shadow:0 0 30px rgba(34,211,238,.25)}
[data-skin="neon"] details{border-color:rgba(34,211,238,.25)}
[data-skin="ref"]{--bg:#121212;--card:#1a1a1a;--fg:#f5f5f5;--muted:#a0a0a0;--accent:#00bfff;--accent2:#7cfc00;--border:#2a2a2a;color-scheme:dark}
[data-skin="ref"] body{background:var(--bg)}
[data-skin="ref"] header{background:#161616;border-bottom:1px solid #262626;box-shadow:none}
[data-skin="ref"] .logo{background:none;-webkit-background-clip:initial;background-clip:initial;color:var(--fg);filter:none;font-weight:800}
[data-skin="ref"] .logo .lg-a{color:#e8e8e8}
[data-skin="ref"] .logo .lg-b{color:#00bfff}
[data-skin="ref"] .logo .lg-c{color:#7cfc00}
[data-skin="ref"] .logo .lg-d{color:var(--muted);font-weight:400}
[data-skin="ref"] .tabs{background:#1a1a1a;border:1px solid #2a2a2a;border-radius:10px;padding:3px;box-shadow:none}
[data-skin="ref"] #tabGames,[data-skin="ref"] #mktBtn,[data-skin="ref"] #setBtn{border:0;background:transparent;color:#cfcfcf;border-radius:7px;padding:6px 14px}
[data-skin="ref"] #tabGames.on,[data-skin="ref"] #mktBtn.on,[data-skin="ref"] #setBtn.on{background:#0284c7;color:#fff;font-weight:600;box-shadow:none}
[data-skin="ref"] header button{border:0;background:transparent;color:#bdbdbd;border-radius:8px}
[data-skin="ref"] header button:hover{color:#00bfff;background:#222;box-shadow:none}
[data-skin="ref"] .kpi{background:#1a1a1a;border:1px solid #2a2a2a;border-radius:10px;box-shadow:none;padding:12px 16px}
[data-skin="ref"] .kpi b{font-size:24px;font-weight:800}
[data-skin="ref"] .kpi:nth-child(1){border-color:rgba(0,191,255,.55);box-shadow:0 0 16px rgba(0,191,255,.25)}
[data-skin="ref"] .kpi:nth-child(1) b{color:#00bfff}
[data-skin="ref"] .kpi:nth-child(2) b{color:#ffffff}
[data-skin="ref"] .kpi:nth-child(3){border-color:rgba(0,255,136,.4);box-shadow:0 0 16px rgba(0,255,136,.18)}
[data-skin="ref"] .kpi:nth-child(3) b{color:#00ff88}
[data-skin="ref"] .kpi:nth-child(4){border-color:rgba(255,107,53,.5);box-shadow:0 0 16px rgba(255,107,53,.2)}
[data-skin="ref"] .kpi:nth-child(4) b{color:#ff6b35}
[data-skin="ref"] .kpi:nth-child(5){border-color:rgba(255,215,0,.45);box-shadow:0 0 16px rgba(255,215,0,.18)}
[data-skin="ref"] .kpi:nth-child(5) b{color:#ffd700}
[data-skin="ref"] .kpi span{color:#a0a0a0;text-transform:uppercase;font-size:10.5px;letter-spacing:.06em}
[data-skin="ref"] .card{background:#1e1e1e;border:1px solid #2a2a2a;border-radius:6px;box-shadow:none;padding:12px}
[data-skin="ref"] .card:hover{transform:translateY(-2px);border-color:#00bfff;box-shadow:0 6px 16px rgba(0,0,0,.4)}
[data-skin="ref"] .card.alert{border-color:#ff5555;animation:alertPulse 1.6s infinite}
[data-skin="ref"] .dot{box-shadow:0 0 0 2px rgba(255,255,255,.85),0 0 6px currentColor}
[data-skin="ref"] .genre{background:#2a2a2a;color:#a0a0a0;border-radius:4px;padding:1px 8px;font-size:11px}
[data-skin="ref"] .btn{background:#00bfff;color:#06121a;border-radius:4px;font-weight:600;box-shadow:none;margin-top:6px}
[data-skin="ref"] .btn:hover{background:#00a3e0;box-shadow:none}
[data-skin="ref"] .pub-btn{background:transparent;border:1px solid #3a3a3a;color:#cfcfcf;border-radius:4px}
[data-skin="ref"] .pub-btn:hover{border-color:#00bfff;color:#7dd3fc;background:rgba(0,191,255,.08)}
[data-skin="ref"] .chip{border-radius:6px}
[data-skin="ref"] .chip.on{background:#0284c7;color:#fff;border-color:#0284c7}
[data-skin="ref"] section.manual{background:#1a1a1a;border:1px solid #2a2a2a;border-radius:8px;box-shadow:none}
[data-skin="ref"] footer{background:#161616;border-top:1px solid #262626;box-shadow:none}
[data-skin="ref"] [data-tip]:hover::after,[data-skin="ref"] [data-tip].pin::after{background:#1e1e1e;color:#eee;border:1px solid #3a3a3a;box-shadow:0 6px 16px rgba(0,0,0,.5)}
[data-skin="ref"] .toast{background:#1e1e1e;color:#f5f5f5;border:1px solid #2a2a2a;border-left:4px solid #00bfff;box-shadow:0 6px 18px rgba(0,0,0,.5)}
[data-skin="ref"] .toast.err{border-left-color:#ff5555}
[data-skin="ref"] .toast.ok{border-left-color:#00ff88}
[data-skin="ref"] .gmodal-box{background:#1a1a1a;border:1px solid #2a2a2a;border-radius:10px;box-shadow:0 12px 40px rgba(0,0,0,.6)}
[data-skin="ref"] .skin{background:#1e1e1e;border:1px solid #2a2a2a;border-radius:8px}
[data-skin="ref"] .skin.on{border-color:#00bfff;box-shadow:none;background:#0b2437}
[data-skin="ref"] a{color:#00bfff;text-shadow:none}
[data-skin="ref"] code{background:#2a2a2a;color:#7dd3fc}
[data-skin="ref"] th{color:#a0a0a0;text-transform:uppercase;font-size:10.5px;letter-spacing:.06em}
[data-skin="ref"] td{border-bottom:1px solid #262626}
[data-skin="ref"] .gbar .gt{background:#2a2a2a;box-shadow:none}
[data-skin="ref"] .gbar .gf{background:#00bfff;box-shadow:none}
[data-skin="ref"] ::-webkit-scrollbar-thumb{background:#3a3a3a;box-shadow:none}
[data-skin="ref"] ::-webkit-scrollbar-thumb:hover{background:#00bfff}
[data-skin="ref"] .buildhist{background:#1a1a1a;border:1px solid #2a2a2a;box-shadow:0 8px 24px rgba(0,0,0,.5)}
[data-skin="ref"] details{border-color:#2a2a2a}
[data-skin="ref"] .srvdot.ok{background:#00ff88;box-shadow:0 0 6px #00ff88}
[data-skin="ref"] .srvdot.err{background:#ff5555;box-shadow:0 0 6px #ff5555}
</style></head>
<body>
<header><div><h1>$gname <span class="muted">($ggenre)</span></h1>
<div class="muted">ветка <code>$gbr</code> · PR: $gpr · CI: $gci · синк: $gsy · публикация: <b>$gpub</b> · плейс: $gver · build: $VER ($STAMP)</div></div>
<div style="display:flex;gap:8px;align-items:center"><span id="srvDot" class="srvdot" data-tip="сервер: file:// — запусти start.bat в корне репо"></span> <button id="updBtn" data-tip="git fetch + pull --ff-only; при обновлениях — перегенерация + reload">🔄 Обновить</button>
    <button id="qaBtn" data-tip="QA всех веток: sh tools/qa-all.sh (через сервер)">QA</button> <button id="autoBtn" data-tip="автообновление панели каждые 120с (только http-режим start.bat): /update (fetch+pull --ff-only) → при новом build /regen + reload. Клик — вкл/выкл, сохраняется в localStorage. Публикация игр — ТОЛЬКО по кнопке в карточке.">⏱ авто вкл</button> <button id="themeBtn" data-tip="тема светлая/темная, сохраняется в localStorage">☀️ светлая</button> <span id="updNote" class="muted"></span></div></header>
<main>
<div class="card"><h2>Лидерборд LB_$gslug (Open Cloud)</h2><div class="row">$glb</div></div>
<div class="card"><h2>Мета-статы (DataStore meta, раз в 60с)</h2><div class="row">$gmeta</div></div>
<div class="card"><h2>A/B покупки (ab_buys_* из meta — журнал в docs/MONETIZATION.md)</h2><div class="row">$gab</div></div>
<div class="card"><h2>Тренды из бэкапов ('backups')</h2><div id="hist"></div></div>
<div class="card"><h2>Деньги / ROI</h2>
<div class="row">Реклама R$: <input id="sp" type="number" min="0"> · Earned Robux: <input id="ea" type="number" min="0"> <button class="btn" id="sv">Сохранить</button></div>
<div class="row" id="roi" style="margin-top:8px"></div>
<div class="muted">Ad$: 1000 R$ ≈ 3.5$ · DevEx: 1 Earned Robux ≈ 0.0038$ · ROI = Earned$ / Ad$ · <a href="https://github.com/$REPO/blob/main/docs/MONETIZATION.md">MONETIZATION.md</a></div></div>
<div class="card"><h2>Чек-лист публикации — <span id="pubprog">0/$gcheck_n</span> (секции «## N.» из docs/PUBLISH.md ветки; галочки хранятся в localStorage)</h2>
<ul id="publist">$gcheck_html</ul>
<p><a class="btn" href="https://github.com/$REPO/blob/$gbr/docs/PUBLISH.md">PUBLISH.md на GitHub</a> <a class="btn" href="$MAINPAGE">← все игры</a></p></div>
</main>
<script>
(function(){var b=document.getElementById('themeBtn'),h=document.documentElement;
var SKINS=['ref','neon','light','compact'],NAMES={ref:'🔮 референс',neon:'🌃 неон',light:'☀️ светлый',compact:'⌗ компакт'};
function setSkin(s){h.setAttribute('data-skin',s);h.setAttribute('data-theme',s==='light'?'light':'dark');try{localStorage.setItem('studio-skin',s)}catch(e){}if(b)b.textContent=NAMES[s];document.querySelectorAll('.skin').forEach(function(x){x.classList.toggle('on',x.getAttribute('data-skin')===s)})}
window.drmSetSkin=setSkin;
if(b)b.onclick=function(){var c=h.getAttribute('data-skin')||'ref';setSkin(SKINS[(SKINS.indexOf(c)+1)%SKINS.length])};
try{var sk=localStorage.getItem('studio-skin')||'';if(!sk){var t=localStorage.getItem('studio-theme')||'';sk=(t==='light')?'light':'ref'}if(SKINS.indexOf(sk)<0)sk='ref';if(sk==='neon'&&!localStorage.getItem('drm-skin65')){sk='ref';try{localStorage.setItem('drm-skin65','1')}catch(e2){}}setSkin(sk)}catch(e){setSkin('ref')}})();
var HIST=$ghist;
(function(){var k='drm-money-$gslug',sp=document.getElementById('sp'),ea=document.getElementById('ea'),roi=document.getElementById('roi');
function calc(){var s=+sp.value||0,e=+ea.value||0,ad=s*0.0035,ed=e*0.0038;
roi.textContent='Ad$='+ad.toFixed(2)+' · Earned$='+ed.toFixed(2)+' · ROI='+(ad>0?(ed/ad).toFixed(2)+'x':'—');}
function load(){try{var m=JSON.parse(localStorage.getItem(k)||'{}');sp.value=m.sp||0;ea.value=m.ea||0}catch(e){}calc()}
document.getElementById('sv').onclick=function(){try{localStorage.setItem(k,JSON.stringify({sp:sp.value,ea:ea.value}))}catch(e){}calc()};
sp.oninput=calc;ea.oninput=calc;load()})();
(function(){var H=window.HIST||[],el=document.getElementById('hist');if(!el)return;
if(H.length<2){el.textContent='история появится после первых бэкапов (sh tools/opencloud.sh backup)';return}
function spark(vals){var w=280,h=56,mx=Math.max.apply(null,vals)||1;
var p=vals.map(function(v,i){return (i/(vals.length-1)*w).toFixed(1)+','+(h-2-(v/mx*(h-4))).toFixed(1)}).join(' ');
return '<svg width="'+w+'" height="'+h+'" viewBox="0 0 '+w+' '+h+'"><polyline points="'+p+'" fill="none" stroke="var(--accent)" stroke-width="2"/></svg>'}
el.innerHTML='<div class="muted">joins</div>'+spark(H.map(function(p){return p[1]}))+'<div class="muted">coins_online</div>'+spark(H.map(function(p){return p[2]}))+'<div class="muted">flags (анти-cheat)</div>'+spark(H.map(function(p){return p[3]}))})();
</script>
<script>
(function(){var key='drm-pub-$gslug',boxes=document.querySelectorAll('.pubck'),prog=document.getElementById('pubprog');
function upd(){var n=0;boxes.forEach(function(b){if(b.checked)n++});if(prog)prog.textContent=n+'/'+boxes.length}
try{var st=JSON.parse(localStorage.getItem(key)||'[]');boxes.forEach(function(b){if(st.indexOf(b.getAttribute('data-n'))>=0)b.checked=true})}catch(e){}
boxes.forEach(function(b){b.onchange=function(){var st=[];boxes.forEach(function(x){if(x.checked)st.push(x.getAttribute('data-n'))});try{localStorage.setItem(key,JSON.stringify(st))}catch(e){}upd()}});
upd()})();
</script>
<script>
(function(){var sd=document.getElementById('srvDot');if(!sd)return;
if(location.protocol==='http:'){sd.setAttribute('data-tip','сервер '+location.host+' · проверяю /ping...');
fetch('/ping').then(function(r){return r.json()}).then(function(d){sd.classList.add(d.ok?'ok':'err');sd.setAttribute('data-tip','сервер '+location.host+' · build '+(d.build||'?')+(d.ok?' · OK':' · ошибка')+(d.rbx===false?' · СТАРЫЙ сервер без /rbx — перезапусти start.bat':''));if(d.rbx===false)sd.classList.remove('ok');if(d.remote&&d.build&&d.remote!==d.build&&window.drmToast)window.drmToast('на origin/main уже коммит '+d.remote+' (локально build '+d.build+') — нажми 🔄 Обновить','err')}).catch(function(){sd.classList.add('err');sd.setAttribute('data-tip','сервер '+location.host+' · нет ответа')})}
else{sd.setAttribute('data-tip','file:// — запусти start.bat в корне репо: панель откроется на http://127.0.0.1:8377/')}})();
</script>
<script>
(function(){var KEY='drm-autoref',b=document.getElementById('autoBtn'),on=true,timer=null;
try{if(localStorage.getItem(KEY)==='0')on=false}catch(e){}
function paint(){if(b)b.textContent=on?'⏱ авто вкл':'⏱ авто выкл'}
function tick(){if(location.protocol!=='http:'||document.hidden)return;
fetch('/update').then(function(r){return r.json()}).then(function(d){if(d.busy)return;
if(d.updated){fetch('/regen').then(function(){location.reload()});return}
var sd=document.getElementById('srvDot');if(sd)sd.setAttribute('data-tip','сервер '+location.host+' · build '+(d.new||'?')+' · OK · автопроверка каждые 120с')}).catch(function(){})}
function arm(){if(timer)clearInterval(timer);timer=null;if(on)timer=setInterval(tick,120000)}
if(b)b.onclick=function(){on=!on;try{localStorage.setItem(KEY,on?'1':'0')}catch(e){}paint();arm()};
paint();arm()})();
</script>
<script>
(function(){var b=document.getElementById('updBtn'),n=document.getElementById('updNote');if(!b)return;
var label=b.textContent;
function note(t){window.drmToast(t)}
function setBtn(t){b.textContent=t}
b.onclick=function(){b.disabled=true;setBtn('🔄 проверяю...');note('git fetch + pull --ff-only...');
var ac=(typeof AbortController!=='undefined')?new AbortController():null;
var opt=ac?{signal:ac.signal}:{};
if(ac)setTimeout(function(){try{ac.abort()}catch(e){}},180000);
fetch('/update',opt).then(function(r){if(!r.ok)throw new Error('HTTP '+r.status);return r.json()}).then(function(d){if(d.busy){note('обновление уже выполняется — подожди…');setBtn(label);b.disabled=false;return}
if(d.updated){setBtn('🔄 '+d.old+' → '+d.new);note('обновлено, перегенерирую панель...');
fetch('/regen').then(function(){location.reload()});return}
setBtn(label);b.setAttribute('data-tip','уже свежая версия, build '+(d.new||'?')+(d.log?(' · '+d.log.split('\n').pop()):''));
b.disabled=false
}).catch(function(e){setBtn(label);b.setAttribute('data-tip','ошибка: '+e.message+' · открыто: '+location.href+' — если это file://, запусти start.bat и открой http://127.0.0.1:8377/');note('ошибка обновления — см. тултип кнопки');b.disabled=false})}})();
</script>
<script>
window.drmToast=function(msg,type){var box=document.getElementById('toasts');if(!box)return;
var t=document.createElement('div');t.className='toast '+(type||'');t.textContent=msg;box.appendChild(t);
setTimeout(function(){t.classList.add('hide');setTimeout(function(){t.remove()},600)},6000)};
</script>
<div id="toasts"></div>
</body></html>
HTML2
done <<EOF
$GAMES
EOF

[ $n_games -eq 0 ] && echo "ВНИМАНИЕ: 0 игровых веток — проверь gh auth status и git fetch"
echo "панель готова: $OUT ($(wc -c < "$OUT") байт) · игр $n_games/10 · PR $n_pr · CI зелёных $n_ci_ok · build $VER · api=$GH_SRC · $(( $(date +%s) - T0 ))с"
if [ "$WATCH" -gt 0 ]; then
  echo "watch: перегенерация каждые ${WATCH}s (Ctrl+C — стоп)"
  while :; do sleep "$WATCH"; sh "$0" "$OUT"; done
fi
