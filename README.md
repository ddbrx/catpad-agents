# catpad for coding agents

Your agent's pings wait by the notch: the paw fills and a count joins it, one per ping. It's amber when the agent
is done, and coral and pulsing when it's waiting on a permission prompt. Hover over the notch and the cat opens with
the last one ("Claude is done"). Needs catpad 1.3.0 or later. Older versions show an "adoption link isn't valid"
alert for these links, so update first.

It's one link, `catpad://agent?event=done|needs-input&from=claude|codex|cursor|gemini|grok`, opened with
`open -g` so the terminal keeps focus. There's no listener and nothing to keep running.

## Claude Code

As a plugin:

```
/plugin marketplace add ddbrx/catpad-agents
/plugin install catpad@catpad
```

Or by hand in `~/.claude/settings.json`, the contents of `claude-code/hooks/hooks.json`.

## Codex

In `~/.codex/config.toml` (Codex runs `notify` when a turn finishes; `sh -c` drops the JSON it appends):

```toml
notify = ["sh", "-c", "open -g 'catpad://agent?event=done&from=codex' 2>/dev/null || true"]
```

## Anything else

Any tool that can run a command on an event:

```
open -g 'catpad://agent?event=done'
open -g 'catpad://agent?event=needs-input'
```
