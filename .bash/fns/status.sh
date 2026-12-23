# OSC 7501. Only send a short program name, never arguments or command output.
_program_status() {
  [[ -z ${TMUX:-} && -z ${STY:-} && ${TERM:-} != dumb ]] || return 0
  local app=${1##*/}
  [[ $app =~ ^[a-zA-Z0-9_.+-]{1,32}$ ]] || app=bash
  { printf '\033]7501;state=%s:app=%s\033\134' "$2" "$app" >/dev/tty; } 2>/dev/null || :
}

_program_finished() {
  case $2 in
    0) _program_status "$1" 'done' ;;
    130|143) _program_status "$1" idle ;;
    *) _program_status "$1" error ;;
  esac
}

# Isolate traps from the interactive shell. EXIT preserves the command's status.
with-status() {
  if (( $# == 0 )); then
    echo 'Usage: with-status command [args...]' >&2
    return 2
  fi
  _with_status "${1##*/}" "$@"
}

_with_status() (
  # A signal may run EXIT inside a nested function with different arguments.
  local -r _status_app=$1
  trap '_program_finished "$_status_app" "$?"' EXIT
  # A command that handles Ctrl-C itself owns its final exit status.
  trap : INT
  trap 'exit 143' TERM
  _program_status "$1" working
  "${@:2}"
)
