# Общая библиотека для tools/*.sh: общая папка проектов (DRM_ROOT / --root / default G:\Mega\git) и поиск репозиториев в ней.

lib_root() {
  r=${1:-}
  if [ -z "$r" ]; then r=${DRM_ROOT:-G:\\Mega\\git}; fi
  printf '%s' "$r" | tr '\\' '/'
}

lib_repo_dirs() {
  root=$1
  with_root=${2:-no}
  if [ "$with_root" = "yes" ] && [ -d "$root/.git" ]; then
    printf '%s\n' "$root"
  fi
  found=0
  for d in "$root"/*/ "$root"/*/*/; do
    [ -d "$d" ] || continue
    d=${d%/}
    [ -d "$d/.git" ] || continue
    printf '%s\n' "$d"
    found=1
  done
  if [ "$found" -eq 0 ] && [ "$with_root" = "no" ] && [ -d "$root/.git" ]; then
    printf '%s\n' "$root"
  fi
}

lib_all_dirs() {
  root=$1
  {
    for d in "$root"/*/; do
      [ -d "$d" ] || continue
      b=${d%/}
      b=${b##*/}
      case "$b" in .*) continue ;; esac
      printf '%s\n' "${d%/}"
    done
    for d in "$root"/*/*/; do
      [ -d "$d/.git" ] || continue
      printf '%s\n' "${d%/}"
    done
  } | sort -u
}

lib_repo_name() {
  url=$(git -C "$1" remote get-url origin 2>/dev/null) || return 0
  u=$(printf '%s' "$url" | sed 's/\.git$//')
  case "$u" in
    git@github.com:*)     u=${u#git@github.com:} ;;
    *://git@github.com/*) u=${u#*://git@github.com/} ;;
    *://github.com/*)     u=${u#*://github.com/} ;;
    *) return 0 ;;
  esac
  case "$u" in */*) printf '%s\n' "$u" ;; esac
  return 0
}
