# catpad for coding agents

Your agent's pings wait by the notch: the paw fills and counts the turns your agent finished, and it pulses while
an agent waits on a permission prompt, until you answer it or hover over the notch. Several sessions at once are
kept apart, so answering one doesn't quiet another that still waits. Hover over the notch and the cat opens with the
last one ("Claude is done").
Needs catpad 1.3.0 or later. Older versions show an "adoption link isn't valid"
alert for these links, so update first.

It's one link, `catpad://agent?event=done|needs-input|resumed&session=…&from=claude|codex|cursor|gemini|grok`,
opened with `open -g` so the terminal keeps focus. There's no listener and nothing to keep running.

## Claude Code

As a plugin:

```
/plugin marketplace add ddbrx/catpad-agents
/plugin install catpad@catpad
```

The plugin runs `claude-code/hooks/catpad.sh` on Stop, permission prompts, and after tools and prompts, to know
when you answered. It reads the session from the hook's input with `plutil`, which every Mac has, and keeps a
marker file in `$TMPDIR` while a session waits. After a tool call it does nothing unless a session is waiting.

By hand instead, in `~/.claude/settings.json` (one session at a time: the pulse stops when Claude finishes):

```json
"hooks": {
  "Stop": [{ "hooks": [{ "type": "command", "command": "open -g 'catpad://agent?event=done&from=claude' 2>/dev/null || true" }] }],
  "Notification": [{ "matcher": "permission_prompt", "hooks": [{ "type": "command", "command": "open -g 'catpad://agent?event=needs-input&from=claude' 2>/dev/null || true" }] }]
}
```

## Codex

As a plugin:

```
codex plugin marketplace add ddbrx/catpad-agents
codex plugin add catpad@catpad
```

Then open `/hooks` in Codex once and trust catpad's hooks. Codex skips a plugin's hooks until you do, and again
after they change. The plugin runs the same script as Claude Code's (`codex/hooks/catpad.sh`) on Stop,
PermissionRequest, and after tools and prompts.

By hand instead, in `~/.codex/config.toml` (finished turns only, no pulse; `notify` holds one command, so this
replaces any you have, and `sh -c` drops the JSON Codex appends):

```toml
notify = ["sh", "-c", "open -g 'catpad://agent?event=done&from=codex' 2>/dev/null || true"]
```

## Anything else

Any tool that can run a command on an event:

```
open -g 'catpad://agent?event=done'
open -g 'catpad://agent?event=needs-input'
```
