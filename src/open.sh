#!/bin/bash
# Opens the selected project folder in a new Ghostty window or a new Rex session and starts Claude Code.
#
# TERM_APP (set per keyword by filter.py) picks the app: "ghostty" (default) or "rex".
#
# Ghostty >= 1.3 has an AppleScript dictionary: "new window with configuration"
# takes a working directory and an initial input, so no keystrokes and no
# Accessibility permission are needed. Older Ghostty falls back to the
# System Events route (activate, Cmd-N, type the command).
#
# Rex: every project becomes its own Rex session, named after the folder,
# shown in the Rex window you used last (AppleScript "new session ... at").
# The command is typed into the session's shell with the rex CLI, so the
# shell stays when Claude exits. No Accessibility permission needed.
dir="$1"
[ -d "$dir" ] || exit 1

case "${mode:-new}" in
  finder)
    open -R "$dir"
    exit 0
    ;;
  shell)
    cmd=""
    ;;
  continue)
    cmd="claude --continue"
    ;;
  *)
    cmd="claude"
    ;;
esac

open_rex() {
  local rex
  rex=$(command -v rex)
  [ -x "$rex" ] || rex="/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
  [ -x "$rex" ] || return 1

  labels() { "$rex" ls --json 2>/dev/null | /usr/bin/python3 -c \
    'import json,sys; print("\n".join(s.get("label","") for s in json.load(sys.stdin).get("sessions",[])))' 2>/dev/null; }

  if ! pgrep -xq Rex; then
    open -a Rex
    local i
    for i in $(seq 1 50); do "$rex" ls >/dev/null 2>&1 && break; sleep 0.1; done
  fi

  # Session named after the folder; add a number if that name is taken.
  local base name n taken
  base=$(basename "$dir")
  name="$base"
  taken=$(labels)
  n=2
  while printf '%s\n' "$taken" | grep -qxF "$name"; do
    name="$base-$n"; n=$((n + 1))
  done

  osascript \
    -e 'on run argv' \
    -e 'tell application "Rex"' \
    -e 'new session named (item 1 of argv) at (item 2 of argv)' \
    -e 'activate' \
    -e 'end tell' \
    -e 'end run' \
    "$name" "$dir" >/dev/null || return 1

  [ -z "$cmd" ] && return 0
  local i
  for i in $(seq 1 30); do
    "$rex" send -s "$name" "$cmd"$'\n' >/dev/null 2>&1 && return 0
    sleep 0.1
  done
  return 1
}

if [ "${TERM_APP:-ghostty}" = "rex" ]; then
  open_rex
  exit $?
fi

# Preferred: Ghostty AppleScript (1.3+)
if osascript \
  -e 'on run argv' \
  -e 'set theDir to item 1 of argv' \
  -e 'set theCmd to item 2 of argv' \
  -e 'tell application "Ghostty"' \
  -e 'set cfg to new surface configuration' \
  -e 'set initial working directory of cfg to theDir' \
  -e 'if theCmd is not "" then set initial input of cfg to theCmd & linefeed' \
  -e 'set w to new window with configuration cfg' \
  -e 'activate' \
  -e 'activate window w' \
  -e 'end tell' \
  -e 'end run' \
  "$dir" "$cmd" 2>/dev/null; then
  exit 0
fi

# Fallback for Ghostty < 1.3: needs Accessibility permission for Alfred.
[ -n "$cmd" ] && cmd=" && $cmd"
osascript \
  -e 'on run argv' \
  -e 'set theDir to item 1 of argv' \
  -e 'set theCmd to item 2 of argv' \
  -e 'tell application "Ghostty" to activate' \
  -e 'delay 0.3' \
  -e 'tell application "System Events"' \
  -e 'keystroke "n" using command down' \
  -e 'delay 0.4' \
  -e 'keystroke "cd " & quoted form of theDir & theCmd' \
  -e 'key code 36' \
  -e 'end tell' \
  -e 'end run' \
  "$dir" "$cmd"
