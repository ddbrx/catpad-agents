# catpad for coding agents

Your agents wait by the notch: left of the paw, how many sessions are working on a turn; right of it, how many have
finished their turn and wait for your next prompt. The paw fills while any session is done, and pulses while an
agent waits on a permission prompt, until you answer it. A session leaves both counts when you close it, and a done one after 30 quiet minutes. Several
sessions at once are kept apart, so answering one doesn't quiet another that still waits. Hover over the notch and
the cat opens with the latest news ("Claude is done"). catpad's stats count your sessions and finished turns per
agent and day.

Needs catpad 1.3.0 or later; the working and done counts need 1.3.1. Older versions show an "adoption link
isn't valid" alert for these links, so update first.

Each call carries the plugin's version (`v=`, from 1.2.0), so catpad's Settings → agents shows which plugins it
has heard from, their version and when, and offers the update line when one is behind.

From 1.3.0 a turn's start and end also carry the project (`project=`): the name of the git repository the agent
works in (the main one's, from a worktree), or of its folder outside one. catpad's stats can then show your turns
and sessions by project, and the line under the cat says where ("Claude is done in catpad"). Only the folder's name
is sent, and only to catpad: it stays on your Mac, and Settings → agents → "count projects" turns it off and clears
the names. Needs catpad 1.3.4 or later; older versions ignore it.

From 1.4.0 the cat also watches Claude Code's usage limit. When a turn stops on the limit (`limit`, from the
StopFailure hook), the session waits by the paw. When the window opens again and Claude carries on by itself
(`reopened`, from its `quota_auto_resume_fired` notification), the paw turns green and shakes every few seconds until
you visit the notch. If the reset came while the Mac slept and Claude waits for Enter (`quota_auto_resume_stale`),
it pulses as well. Needs Claude Code 2.1.234 or later, with auto-continue at usage limits on, and catpad 1.3.7 or
later; older versions ignore these events.

It's one link, `catpad://agent?event=working|done|needs-input|resumed|ended|limit|reopened&session=…&from=claude|codex|antigravity|cursor|gemini|grok&project=…`,
opened with `open -g` so the terminal keeps focus. There's no listener and nothing to keep running. It goes only to a
running catpad (`pgrep -xq catpad`): quit catpad and your agents leave it alone, rather than opening it again.

## Claude Code

catpad 1.3.5 or later installs it from Settings → agents, in one click. Or in a terminal:

```
claude plugin marketplace add ddbrx/catpad-agents; claude plugin install catpad@catpad
```

Or inside Claude Code:

```
/plugin marketplace add ddbrx/catpad-agents
/plugin install catpad@catpad
```

The plugin runs `claude-code/hooks/catpad.sh` when you send a prompt (working), on Stop (done), on permission
prompts (needs-input), after tools (resumed, to know when you answered), at SessionEnd (ended), when a turn stops on
the usage limit (limit) and when the limit resets (reopened). It reads the session from the
hook's input with `plutil`, which every Mac has, and keeps a marker file in `$TMPDIR` while a session waits. After a tool call it does nothing unless a session is waiting.

By hand instead, in `~/.claude/settings.json` (one session at a time: the pulse stops when Claude finishes):

```json
"hooks": {
  "Stop": [{ "hooks": [{ "type": "command", "command": "pgrep -xq catpad && open -g 'catpad://agent?event=done&from=claude' 2>/dev/null || true" }] }],
  "Notification": [{ "matcher": "permission_prompt", "hooks": [{ "type": "command", "command": "pgrep -xq catpad && open -g 'catpad://agent?event=needs-input&from=claude' 2>/dev/null || true" }] }]
}
```

## Codex

catpad 1.3.5 or later installs it from Settings → agents, in one click. Or in a terminal:

```
codex plugin marketplace add ddbrx/catpad-agents && codex plugin add catpad@catpad
```

Then open `/hooks` in Codex once and trust catpad's hooks. Codex skips a plugin's hooks until you do, and again
after they change. The plugin runs the same script as Claude Code's (`codex/hooks/catpad.sh`) on
UserPromptSubmit, Stop, PermissionRequest, PostToolUse and SessionEnd.

By hand instead, in `~/.codex/config.toml` (finished turns only, no pulse; `notify` holds one command, so this
replaces any you have, and `sh -c` drops the JSON Codex appends):

```toml
notify = ["sh", "-c", "pgrep -xq catpad && open -g 'catpad://agent?event=done&from=codex' 2>/dev/null || true"]
```

## Antigravity

catpad installs it from Settings → agents, in one click. Or in a terminal:

```
agy plugin install https://github.com/ddbrx/catpad-agents/tree/main/antigravity
```

The plugin runs `antigravity/hooks/catpad.sh` on PreInvocation (working, on the first model call of a turn) and Stop
(done).

## Anything else

Any tool that can run a command on an event:

```
pgrep -xq catpad && open -g 'catpad://agent?event=done'
pgrep -xq catpad && open -g 'catpad://agent?event=needs-input'
```
