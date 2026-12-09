#!/bin/sh
# catpad for Antigravity: tells the cat by the notch how this session is doing.
# $1: working (PreInvocation, gated on invocationNum == 0) or done (Stop).
# Antigravity parses hook stdout strictly as JSON, so always emit {} on exit.
trap 'printf "{}"' EXIT

version=1.4.0
event="$1"
from="antigravity"

case "$event" in
  working|done) ;;
  *) exit 0 ;;
esac

input=$(cat)
field() { printf '%s' "$input" | plutil -extract "$1" raw -o - - 2>/dev/null; }

# PreInvocation fires before every model call in a turn; only emit working on the first one.
if [ "$event" = working ]; then
  invocation=$(field invocationNum)
  if [ -n "$invocation" ] && [ "$invocation" != 0 ]; then
    exit 0
  fi
fi

session=$(field conversationId | tr -cd 'A-Za-z0-9-')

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
cwd=$(field cwd)
[ -d "$cwd" ] || cwd=$(field workspacePaths.0)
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

open -g -a "$app" "catpad://agent?event=$event&from=$from&session=$session&v=$version$project" >/dev/null 2>&1
exit 0
