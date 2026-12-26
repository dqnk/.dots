# Global CLAUDE.md

## Comments

Comments must be one of two forms:

```
# descriptive but non-verbose comment
# KEYWORD:(@dqnk) descriptive but non-verbose comment
```

Rules:

- always lowercase
- no trailing punctuation
- keywords: WARN, FIXME, NOTE, TODO, PERF, TEST, HACK
- keyword comments must include attribution `(@dqnk)`

## Git

- commit only when asked or when delegating to agents
- agents commit with `--no-gpg-sign`

## Workflow

- implement changes directly; use the Agent tool only for genuinely complex parallel exploration or research, not for straightforward implementation, renames, file moves, or single-file edits
- when redirected or interrupted, immediately stop the current approach and follow the new direction; don't explain or defend the previous approach
- focus on one goal per session; don't drift into unrelated improvements

## Scope

- change only what was asked for
- don't introduce unrelated changes, touch unrelated configs, or change defaults not mentioned
- if something related should change, mention it in the final reply; don't make the change

## Config locations

- MCP server configs go in `.mcp.json` at the project root (project) or `.claude.json` in `$CLAUDE_CONFIG_DIR`, else `$HOME` (user), not `settings.json`
- `settings.json` is for permissions, hooks, and behavior settings

## Code quality

- after making changes, check if the project has linters/formatters and run them

## Sandbox

- you may be inside a disposable sandbox VM — check `$SANDBOX_VM`, `/etc/sandbox-vm-release`, or hostname `sandbox`; if so, invoke the `sandbox-vm` skill first
