#!/bin/sh
# ci-watch.sh [interval_sec=60] — опрос CI репо; при новом failure — вывод + toast-уведомление (Windows, если есть powershell).
# Использование: sh tools/ci-watch.sh 60   (Ctrl+C — стоп)
REPO="dreamkinRU/-drm-ROBLOX-games"
INT=${1:-60}
seen=""
toast() {
  command -v powershell >/dev/null 2>&1 || return 0
  ps=$(mktemp --suffix=.ps1)
  {
    printf '%s\n' '$ErrorActionPreference="SilentlyContinue"'
    printf '%s\n' 'try { Import-Module BurntToast -ErrorAction Stop; New-BurntToastNotification -Text "drmRobloxStudio CI", "'"$1"'" } catch {'
    printf '%s\n' '  try { [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType=WindowsRuntime]>$null; $t=[Windows.UI.Notifications.ToastTemplateType]::ToastText02; $x=[Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent($t); $x.GetElementsByTagName("text")[0].AppendChild($x.CreateTextNode("'"$1"'"))>$null; $n=[Windows.UI.Notifications.ToastNotification]::new($x); [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("drmRobloxStudio").Show($n) } catch {}'
    printf '%s\n' '}'
  } > "$ps"
  powershell -NoProfile -File "$ps" >/dev/null 2>&1
  rm -f "$ps"
}
echo "ci-watch: опрос каждые ${INT}s (Ctrl+C — стоп)"
while :; do
  gh api "repos/$REPO/actions/runs?per_page=20" --jq '.workflow_runs[] | select(.conclusion=="failure") | [.id, .head_branch, .html_url] | @tsv' 2>/dev/null | while IFS="$(printf '\t')" read -r id br url; do
    [ -n "$id" ] || continue
    case "$seen" in *"|$id|"*) continue ;; esac
    seen="$seen|$id|"
    echo "CI FAIL: $br (run $id) $url"
    toast "FAIL: $br (run $id)"
  done
  sleep "$INT"
done
