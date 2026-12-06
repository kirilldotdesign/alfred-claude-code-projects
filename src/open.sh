#!/bin/bash
# Opens the selected project folder in a NEW terminal window and starts Claude Code.
#
# TERMINAL (workflow configuration) picks the app: "ghostty" (default) or "rex".
#
# Ghostty >= 1.3 has an AppleScript dictionary: "new window with configuration"
# takes a working directory and an initial input, so no keystrokes and no
# Accessibility permission are needed. Older Ghostty falls back to the
# System Events route (activate, Cmd-N, type the command).
#
# Rex: "New Window" creates a window that shows a fresh session. The script
# finds that session with the rex CLI, names it after the project folder and
# types the command into its shell. No Accessibility permission needed.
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

  sessions() { "$rex" ls --json 2>/dev/null | /usr/bin/python3 -c \
    'import json,sys; d=json.load(sys.stdin); d=d.get("sessions",d) if isinstance(d,dict) else d; print("\n".join(s.get("session_id") or s.get("id") for s in d))' 2>/dev/null | sort; }

  pgrep -xq Rex || { open -a Rex; sleep 1.5; }
  local before after sid i
  before=$(sessions)
  osascript -e 'tell application "Rex"' \
            -e 'perform (first action whose id is "client.window.new")' \
            -e 'activate' \
            -e 'end tell' >/dev/null || return 1

  # Wait for the window's new session to show up on the server.
  for i in $(seq 1 30); do
    after=$(sessions)
    sid=$(comm -13 <(echo "$before") <(echo "$after") | head -1)
    [ -n "$sid" ] && break
    sleep 0.1
  done
  [ -n "$sid" ] || return 1

  # Name the session after the folder; add a number if that name is taken.
  local name n
  name=$(basename "$dir")
  "$rex" session rename "$sid" "$name" >/dev/null 2>&1 || {
    for n in 2 3 4 5 6 7 8 9; do
      "$rex" session rename "$sid" "$name-$n" >/dev/null 2>&1 && break
    done
  }

  local q line
  q="'${dir//\'/\'\\\'\'}'"
  line="cd $q"
  [ -n "$cmd" ] && line="$line && $cmd"
  "$rex" send -s "$sid" "$line"$'\n' >/dev/null
}

if [ "${TERMINAL:-ghostty}" = "rex" ]; then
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
