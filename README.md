[![GitHub main branch check runs](https://img.shields.io/github/check-runs/vncsmyrnk/agents/main?style=plastic&logo=github&label=CI%20workflow)](https://github.com/vncsmyrnk/agents/actions/workflows/ci.yaml)

A single, generic [`AGENTS.md`](AGENTS.md) and [`config.json`](config.json) shared across AI CLI agents. `AGENTS.md` defines the **behavioral base layer** — *how* an agent should work (clarify, plan, get approval, journal, document, commit) — while `config.json` defines the shared **configuration contract** (filesystem/network sandbox, MCP servers, permissions, notifications) compiled into each agent's native format at build time.

## Install

```bash
autoreconf -fi
./configure --prefix="$HOME/.local"
make && make install
```

This compiles `AGENTS.md` and `config.json` into the locations each agent reads on startup:

| Tool | Location |
| --- | --- |
| Claude Code | `~/.claude/CLAUDE.md`, `~/.claude/settings.json`, `~/.claude/settings.unattended.json`, `~/.claude/default.mcp.json` |
| OpenCode | `~/.config/opencode/AGENTS.md`, `~/.config/opencode/opencode.json`, `~/.config/opencode/cli.json`, `~/.config/opencode/srt-settings.json`, `~/.config/opencode/Caddyfile` |

### Private settings (`~/.config/agents/private.json`)

Company- or machine-specific settings live in `~/.config/agents/private.json` (configurable via `./configure --with-private-config=FILE`). During `make`, `build/merge-json` deep-merges `config.json` with `private.json` (concatenating arrays) before `build/compile-config` translates the merged contract into all Claude Code, OpenCode, Caddy, and `agents` launcher outputs.

Example (`~/.config/agents/private.json`):

```json
{
  "network": {
    "allowedDomains": ["*.example.internal"]
  },
  "mcp": {
    "internal-gw": {
      "type": "remote",
      "url": "https://mcp.example.internal/mcp",
      "auth": {
        "bearerCmd": "sops exec-env ~/.config/sops/env 'printenv INTERNAL_MCP_KEY'"
      },
      "allow": ["read_tool"],
      "ask": ["write_tool"]
    }
  }
}
```

### Launcher (`agents`)

`make install` installs the `agents` wrapper:

- `agents claude [--agents-unattended] [args...]` — passes `--mcp-config ~/.claude/default.mcp.json` (and `--settings ~/.claude/settings.unattended.json` when unattended).
- `agents opencode [--agents-unattended] [args...]` — starts a single host-side Caddy v2 reverse proxy on `127.0.0.2:19876` (evaluating each MCP server's `auth.bearerCmd` on the host so tokens never enter the sandbox) and wraps `opencode --standalone` in `srt` using `~/.config/opencode/srt-settings.json` (setting `AGENTS_UNATTENDED=1` + `--auto` when unattended).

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
| Curated local memories | `memory/` |
| Reusable scripts | `scripts/` |
| Shared retrieval index | `index.md` |

Vendor-specific directories such as `~/.claude` and `~/.config/opencode` remain tool
configuration and installation locations, not knowledge-base roots. Canonical
project documentation stays in its project; temporary scripts stay in local,
non-project session storage. Existing indexed legacy records remain readable;
relocation requires explicit approval.

## Precedence

The rules in `AGENTS.md` are the base layer. A project's own `AGENTS.md` and any explicit in-session user instruction take precedence over it — see the **Precedence** section in [`AGENTS.md`](AGENTS.md).
