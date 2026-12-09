# WSL helpers: open files in Notepad++ and folders in Windows Explorer.
command -v wslpath &> /dev/null || return 0

# Windows path for a WSL path; also works for files that don't exist yet.
_winpath() {
  local path dir
  path=$(realpath -m -- "${1:-.}") || return 1
  if [ -e "$path" ]; then
    wslpath -w "$path"
  else
    dir=$(wslpath -w "${path%/*}") || return 1
    printf '%s\\%s\n' "${dir%\\}" "${path##*/}"
  fi
}

# Open files in Notepad++
np() {
  local file
  local -a paths=()
  for file in "$@"; do
    paths+=("$(_winpath "$file")") || return 1
  done
  (notepad++.exe "${paths[@]}" &)
}

# Open a folder (default: current) in Explorer; a file opens its folder.
xp() {
  local dir
  dir=$(realpath -m -- "${1:-.}") || return 1
  [ -d "$dir" ] || dir=${dir%/*}
  (explorer.exe "$(_winpath "$dir")" &)
}
