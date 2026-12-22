[![GitHub main branch check runs](https://img.shields.io/github/check-runs/vncsmyrnk/agents/main?style=plastic&logo=github&label=CI%20workflow)](https://github.com/vncsmyrnk/agents/actions/workflows/ci.yaml)

A single, generic [`AGENTS.md`](AGENTS.md) shared across every AI CLI agent. It defines the **behavioral base layer** — *how* an agent should work (clarify, plan, get approval, journal, document, commit) — independent of any specific project.

Instead of maintaining one instruction file per tool, this repo keeps one source of truth.

## Install

```bash
autoreconf -fi
./configure --prefix="$HOME/.local"
make && make install
```

This copies `AGENTS.md` into the locations each agent reads on startup:

| Tool | Location |
| --- | --- |
| Claude Code | `~/.claude/CLAUDE.md`, `~/.claude/settings.json`, `~/.claude/settings.unattended.json` |
| OpenCode | `~/.config/opencode/AGENTS.md`, `~/.config/opencode/opencode.json`, `~/.config/opencode/cli.json`, `~/.config/opencode/srt-settings.json`, `~/.config/opencode/Caddyfile` |

### Private settings

Company- or machine-specific settings (e.g. MCP permission rules naming internal tools) live in gitignored `*.private.json` files that `make install` merges into the installed configs (requires `jq`: objects deep-merge and arrays are concatenated):

- Claude Code: `.claude/settings.private.json` → `~/.claude/settings.json`, `.claude/default.mcp.private.json` → `~/.claude/default.mcp.json`.
- OpenCode: `.opencode/opencode.private.json` → `~/.config/opencode/opencode.json`, `.opencode/cli.private.json` → `~/.config/opencode/cli.json`, `.opencode/srt-settings.private.json` → `~/.config/opencode/srt-settings.json`.

Example (`.claude/settings.private.json`):

```json
{ "permissions": { "allow": ["mcp__internal__read_tool"], "ask": ["mcp__internal__write_tool"] } }
```

### Launcher (`agents`)

`make install` installs the `agents` wrapper and `agents-monitor` CLI:

- `agents claude [--agents-unattended] [args...]` — passes `--mcp-config ~/.claude/default.mcp.json` (and `--settings ~/.claude/settings.unattended.json` when unattended).
- `agents monitor [--due] [--status STATUS] [--project PATH] [--all] [--json|--tsv] [--validate]` — delegates to `agents-monitor` to list and validate entries in `~/.local/share/agent-memory/monitors/index.md`, sorted by due state, UTC `Next check` timestamp, and status (allowlisted read-only inside both sandboxes).
- `agents opencode [--agents-unattended] [args...]` — wraps `opencode --standalone` in `srt` using `~/.config/opencode/srt-settings.json` (and sets `AGENTS_UNATTENDED=1` + `--auto` when unattended).

Notes on OpenCode parity with Claude Code:

- `srt` provides the OS-level filesystem/network sandbox (`--standalone` ensures the server and tools run inside `srt` rather than the host background service).
- Remote MCP servers: `github` connects through a host-side Caddy v2 reverse proxy launched by `agents opencode` (injecting `gh auth token` outside `srt`); `context7` uses OpenCode's native OAuth (`/mcps` or `opencode mcp auth`) or API-key headers via `.opencode/opencode.private.json`.
- Claude-specific features without 1:1 OpenCode equivalents — bash `statusLine`, Claude marketplace plugins, and the unattended `SessionStart` shell hook — are intentionally omitted.

## Skills

Reusable [Agent Skills](https://code.claude.com/docs/en/skills) live under [`skills/`](skills), one directory per skill (`skills/<name>/SKILL.md` plus any supporting files). `SKILL.md` is a shared, cross-tool format, so the same skill is distributed to every supported agent.

`make install` copies each skill directory into each tool's skills path:

| Tool | Location |
| --- | --- |
| Claude Code | `~/.claude/skills/<name>` |
| OpenCode | `~/.config/opencode/skills/<name>` |

### Included skills

- `add-agents-requirement` — guides safe edits to the shared `AGENTS.md`
  behavioral rules.
- `brainstorm` — interviews the user to capture the goal document, first
  assumptions, a working hypothesis, and clear goals before drafting.
- `discussion` — pressure-tests a clear goal and partial approach as a loyal
  opposition, to avoid already-solved problems and proven-bad paths.
- `monitor` — tracks, triages, and reschedules topics monitored over time (and
  topics explicitly confirmed `not-monitored`) under
  `~/.local/share/agent-memory/monitors/`, keeping topic-specific probes and
  scripts in `monitors/<name>/`.
- `pre-change-gate` — the gate every non-trivial change passes before editing: explore,
  clarify, cover impact, define validation, plan, and get approval.
- `session-journal` — uses sanitized local memory as the first documentation
  layer for session activity, persisted external/MCP/pasted artifacts,
  decisions, and reusable operational patterns; maintains a shared index at
  `~/.local/share/agent-memory/index.md` for retrieving journals and canonical
  project information across sessions.

## Local knowledge base

All agents use `~/.local/share/agent-memory/`, outside project storage:

| Content | Path under the shared root |
| --- | --- |
| Session journals | `journals/` |
| Fetched, MCP, and pasted artifacts | `journals/<journal-stem>/` |
| Ongoing monitors and `not-monitored` index | `monitors/` (`monitors/index.md`) |
| Monitor-specific scripts, probes, and snapshots | `monitors/<monitor-stem>/` |
| Curated local memories | `memory/` |
| Reusable scripts | `scripts/` |
| Shared retrieval index | `index.md` |

Vendor-specific directories such as `~/.claude` and remain tool
configuration and installation locations, not knowledge-base roots. Canonical
project documentation stays in its project; temporary scripts stay in local,
non-project session storage. Existing indexed legacy records remain readable;
relocation requires explicit approval.

## Precedence

The rules in `AGENTS.md` are the base layer. A project's own `AGENTS.md` and any explicit in-session user instruction take precedence over it — see the **Precedence** section in [`AGENTS.md`](AGENTS.md).
