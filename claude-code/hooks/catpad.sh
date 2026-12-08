#!/bin/sh
# catpad for coding agents: tells the cat by the notch how this session is doing.
# $1: working (a prompt was sent, a turn starts), done (the agent finished its turn), needs-input (a permission
#     prompt is up), resumed (the user answered it), ended (the session closed), limit (the turn stopped on a usage
#     limit), reopened (the limit reset and Claude carries on) or reopened-waits (it reset while the Mac slept, and
#     Claude waits for Enter).
# $2: the agent, for the line under the cat (claude, codex).
# The hook's JSON on stdin carries the session, so one session answering doesn't quiet another that still waits,
# and the folder the agent works in: its git repository's name is the project, for catpad's stats by project. The
# name stays on the Mac: catpad keeps it in its own stats, and Settings → agents → "count projects" turns it off.
# This plugin's version, so catpad's Settings can show it is installed and whether it is current.
version=1.4.0
event="$1"
from="${2:-claude}"
dir="${TMPDIR:-/tmp}"

# Runs after every tool call: leave at once unless some session is waiting.
if [ "$event" = resumed ]; then
  set -- "$dir"/catpad-waiting-*
  [ -e "$1" ] || exit 0
fi

input=$(cat)
field() { printf '%s' "$input" | plutil -extract "$1" raw -o - - 2>/dev/null; }
session=$(field session_id | tr -cd 'A-Za-z0-9-')
mark="$dir/catpad-waiting-$session"

case "$event" in
  needs-input) : > "$mark" ;;
  resumed) [ -e "$mark" ] || exit 0; rm -f "$mark" ;;
  working|done|ended|limit|reopened|reopened-waits) rm -f "$mark" ;;
  *) exit 0 ;;
esac

# Only a running catpad hears it: one the user quit stays quit (open would launch it). And that very one, by its
# path: with several copies on the Mac (an Xcode build beside the app), the link alone may go to another.
# The newest, if two run.
pid=$(pgrep -nx catpad) || exit 0
app=$(ps -o comm= -p "$pid")
app="${app%/Contents/MacOS/*}"
[ -d "$app" ] || exit 0

# The project, for a turn's start and end: the repository's folder name (the main one's, from a worktree), else the
# folder's own. git only when the command line tools are in, or macOS would offer to install them on every call.
project=
if [ "$event" = working ] || [ "$event" = done ]; then
  cwd=$(field cwd)
  if [ -d "$cwd" ]; then
    root=
    if xcode-select -p >/dev/null 2>&1; then
      common=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) &&
        case "$common" in */.git) root="${common%/.git}" ;; *) root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) ;; esac
    fi
    name=$(basename "${root:-$cwd}")
    # Every byte as %XX: any folder name makes a valid link.
    [ "$name" = / ] || project="&project=$(printf '%s' "$name" | od -An -tx1 -v | tr -d ' \n' | sed 's/../%&/g')"
  fi
fi

# The reset while the Mac slept: the window is open, and Claude waits for the user.
[ "$event" = reopened-waits ] && event="reopened&waits=1"

open -g -a "$app" "catpad://agent?event=$event&from=$from&session=$session&v=$version$project" 2>/dev/null
exit 0
