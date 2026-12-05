#!/bin/sh
# catpad for coding agents: tells the cat by the notch how this session is doing.
# $1: done (the agent finished its turn), needs-input (a permission prompt is up), or resumed (the user answered it).
# $2: the agent, for the line under the cat (claude, codex).
# The hook's JSON on stdin carries the session, so one session answering doesn't quiet another that still waits.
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
  done) rm -f "$mark" ;;
  *) exit 0 ;;
esac

open -g "catpad://agent?event=$event&from=$from&session=$session" 2>/dev/null
exit 0
