# agent-skills

Small, reusable skills for coding agents (pi, Claude Code and similar harnesses that read `SKILL.md`).

| Skill | What it does |
|---|---|
| [`credential-audit`](skills/credential-audit) | Lists the access an agent could use, derived from environment variable names, connectors/MCP servers and signed-in CLIs. Read-only; never prints secret values. |

## Use
- **pi:** copy or symlink `skills/<name>` into `~/.pi/agent/skills/`.
- **Claude Code:** copy or symlink `skills/<name>` into `~/.claude/skills/`.

## Licence
MIT
