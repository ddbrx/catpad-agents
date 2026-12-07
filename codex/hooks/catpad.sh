#!/bin/sh
# catpad for coding agents: tells the cat by the notch how this session is doing.
# $1: working (a prompt was sent, a turn starts), done (the agent finished its turn), needs-input (a permission
#     prompt is up), resumed (the user answered it), or ended (the session closed).
# $2: the agent, for the line under the cat (claude, codex).
# The hook's JSON on stdin carries the session, so one session answering doesn't quiet another that still waits.
# This plugin's version, so catpad's Settings can show it is installed and whether it is current.
version=1.2.0
event="$1"
from="${2:-claude}"
dir="${TMPDIR:-/tmp}"

# Runs after every tool call: leave at once unless some session is waiting.
if [ "$event" = resumed ]; then
  set -- "$dir"/catpad-waiting-*
  [ -e "$1" ] || exit 0
fi

session=$(plutil -extract session_id raw -o - - 2>/dev/null | tr -cd 'A-Za-z0-9-')
mark="$dir/catpad-waiting-$session"

case "$event" in
  needs-input) : > "$mark" ;;
  resumed) [ -e "$mark" ] || exit 0; rm -f "$mark" ;;
  working|done|ended) rm -f "$mark" ;;
  *) exit 0 ;;
esac

# Only a running catpad hears it: one the user quit stays quit (open would launch it). And that very one, by its
# path: with several copies on the Mac (an Xcode build beside the app), the link alone may go to another.
# The newest, if two run.
pid=$(pgrep -nx catpad) || exit 0
app=$(ps -o comm= -p "$pid")
app="${app%/Contents/MacOS/*}"
[ -d "$app" ] || exit 0
open -g -a "$app" "catpad://agent?event=$event&from=$from&session=$session&v=$version" 2>/dev/null
exit 0
