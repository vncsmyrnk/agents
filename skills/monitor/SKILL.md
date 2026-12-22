---
name: monitor
description: Use when a session begins, when planning, running, or rescheduling delayed/multi-phase checks (post-deploy backstops, campaigns, cohorts), or when explicitly deciding not to monitor a topic over time.
---

# Ongoing monitoring

## Overview

Track topics that require observation across time — post-deploy backstops,
phased rollouts, date-bounded campaigns, and cohort outcomes — separately from
chronological `journals/` and durable `memory/`. Also record explicit decisions
*not* to monitor a topic so later sessions see a settled decision rather than a
missing check.

## Required layout

Store all monitoring records under `~/.local/share/agent-memory/monitors/`,
outside all projects:

| Content | Required location |
| --- | --- |
| Shared monitoring index | `~/.local/share/agent-memory/monitors/index.md` |
| Per-topic monitor spec & check log | `~/.local/share/agent-memory/monitors/<monitor-stem>.md` |
| Topic-specific scripts, probes, queries, and run snapshots | `~/.local/share/agent-memory/monitors/<monitor-stem>/` |

Keep monitoring-specific scripts, SQL/HTTP probes, baselines, and sanitized run
artifacts inside `~/.local/share/agent-memory/monitors/<monitor-stem>/` so each
monitor is self-contained. Promote a script to
`~/.local/share/agent-memory/scripts/` (and register it there) only when it is
generalized for reuse across unrelated topics. Do not bury time-bounded
checklists inside `~/.local/share/agent-memory/memory/`.

## Index and statuses

Use `~/.local/share/agent-memory/monitors/index.md` as the cross-agent entry
point. Create it if it does not exist. Required columns:

| Field | Content |
| --- | --- |
| Project | Absolute repository root, or `non-project` |
| Topic | Concise topic name and scope |
| Status | `active` \| `paused` \| `concluded` \| `not-monitored` |
| Next check | Strict UTC ISO-8601 date/timestamp (`YYYY-MM-DD` or `YYYY-MM-DDTHH:MMZ`) for the earliest pending checkpoint, or `—` when `concluded`, `not-monitored`, or `paused` on a pure external event without a date. Never put prose here |
| Trigger | Checkpoint context, unblock condition, phase boundary, sample threshold, subsequent checkpoints, or `—` when `concluded`/`not-monitored` |
| Monitor & artifacts | Absolute path to `monitors/<monitor-stem>.md` (plus companion scripts/probes), or the decision journal when `not-monitored` has no standalone file |
| Summary / rationale | Current backstop state, final verdict, or explicit reason for `not-monitored` (plus canonical issue/PR links) |

Status semantics:

- `active` — open checkpoints remain; surface at session start for the matching
  project when due or approaching.
- `paused` — blocked on an external event or user decision; state the unblock
  condition in `Trigger` and set `Next check` to the target date/time, or a
  fallback review date when the external unblock can occur unnoticed (use `—`
  only when unblock requires explicit user/in-session action).
- `concluded` — stop condition met (`PASS` or escalated `FAIL`); set
  `Next check` to `—` and retain the row and final verdict for provenance.
- `not-monitored` — explicitly evaluated and confirmed *not* to be monitored
  continuously; set `Next check` to `—` and record why (e.g., low risk, covered
  by generic alerts, or unobservable without new metrics), any residual
  time-only risks, and any optional one-off spot check.

## Per-topic monitor record (`monitors/<monitor-stem>.md`)

Create a topic file for every `active` or `paused` monitor (optional for
`not-monitored` when the index row and session journal suffice):

1. **Context & canonical links** — project root, deploy/event timestamp (`T0`),
   commit/build stamp, and linked journals/issues/PRs.
2. **Oracle & backstop criteria** — explicit `PASS`, `FAIL`, and `INCONCLUSIVE`
   conditions, including minimum sample counts, sample aging windows,
   non-circular baselines, and positive/negative controls.
3. **Checkpoints** — scheduled times, phase boundaries, or routine runs to
   verify.
4. **Probes & scripts (`monitors/<monitor-stem>/`)** — exact read-only commands
   or companion scripts, distinguishing checks the agent can run directly from
   outside-sandbox user runs.
5. **Stop condition** — what concludes the monitor or triggers escalation.
6. **Check log** — append-only entries recording either:
   - a check run: exact snapshot timestamp, sample counts, verdict (`PASS` /
     `FAIL` / `INCONCLUSIVE`), and links to sanitized outputs in
     `monitors/<monitor-stem>/`; or
   - a `RESCHEDULED` deferral: timestamp, missed/prior `Next check`, why the
     check was deferred rather than run, and the new UTC `Next check` (never
     counted as a verdict).

## Workflow

1. **Session start:** run `agents monitor --project .` (or `agents monitor --due`
   for cross-project triage; falls back to reading
   `~/.local/share/agent-memory/monitors/index.md` directly if uninstalled).
   Surface any `DUE` (or relevant `UPCOMING` / unblocked `paused`) items and
   read their linked monitor specs.
2. **Register or decide:** when a change ships, a campaign window opens, or the
   user asks whether to keep monitoring:
   - If monitoring applies, create `monitors/<monitor-stem>.md`, place its
     probes/scripts in `monitors/<monitor-stem>/`, and add an `active` row to
     `monitors/index.md` with a strict UTC ISO-8601 `Next check`.
   - If the confirmed outcome is *not* to monitor, add or update a
     `not-monitored` row (`Next check`: `—`) in `monitors/index.md` with the
     rationale and linked journal.
   - When a monitor supersedes or absorbs an existing row, close or link the
     absorbed row in the same edit so it does not go stale.
3. **Execute a check:** run probes read-only, persist sanitized outputs in
   `monitors/<monitor-stem>/`, record the snapshot timestamp before claiming
   zero events, evaluate against the backstop (`INCONCLUSIVE` when sample count
   or aging threshold is unmet), append to the check log, update
   `monitors/index.md` (`Next check`, `Trigger`, or `Status: concluded`), and
   verify with `agents monitor --validate`.
4. **Triage or reschedule due items:** never finish handling a monitor leaving
   an `active` or timed `paused` row with a past `Next check`. First check
   whether another monitor, journal, or issue already satisfied the checkpoint;
   then pick one disposition:
   - **Run now** (step 3) if a hard deadline, money, user access, or
     irreversible window is at risk before the next realistic check.
   - **Conclude** (`Status: concluded`, `Next check: —`) when existing evidence
     already meets the stop condition, linking that evidence.
   - **Pause** (`Status: paused`) when blocked on an external event or decision,
     setting a fallback review date in `Next check` whenever the unblock event
     can happen unnoticed.
   - **Reschedule** when deferring is safe: set `Next check` to strict UTC
     ISO-8601 (`YYYY-MM-DD` or `YYYY-MM-DDTHH:MMZ`) at the earliest date that
     still leaves time to act before any need-by/stop deadline, refresh
     `Trigger` if the schedule changed, and append a `RESCHEDULED` entry to
     `monitors/<monitor-stem>.md`'s check log recording the missed `Next check`
     and reason. Rescheduling is not a verdict — do not record `PASS` or relax
     sample/aging thresholds. Before rescheduling a checkpoint a second
     consecutive time without new evidence or state change, ask the user whether
     to run it now, re-scope its cadence, pause it, or mark it
     `not-monitored` / `concluded`.
   Verify edits with `agents monitor --validate`.
5. **Promote durable learnings:** if a check uncovers a lasting project fact or
   reusable cross-topic tool, promote it to its canonical home (`memory/`,
   `scripts/`, or project docs) and record session activity via
   **session-journal**.
6. **Write safely:** apply the sanitization and file-tool rules from
   **session-journal** (redact secrets/tokens, write via `Write`/`Edit` with
   absolute paths rather than shell heredocs). Local `monitors/` writes share
   the `AGENTS.md` journal-write gate exception; outward actions (posting
   comments, editing issues, mutating external state) still require
   **pre-change-gate**.

## Example (`monitors/index.md`)

```markdown
| Project | Topic | Status | Next check | Trigger | Monitor & artifacts | Summary / rationale |
| --- | --- | --- | --- | --- | --- | --- |
| /path/to/api | Checkout refusal cancel (#412) | active | 2026-11-30 | ≥3 refusals aged ≥12h + D+2 sync | /home/user/.local/share/agent-memory/monitors/2026-11-27-checkout-refusal-412.md (+ dir: check-ledger.py, sync-check.sql) | T0 27/11 13:59Z; 1/3 refusals so far (INCONCLUSIVE) |
| /path/to/api | Quote validation rollout (#510) | not-monitored | — | — | /home/user/.local/share/agent-memory/journals/2026-12-10-postdeploy-510.md | UI + 30m metrics clean; 400s mix causes (~2 quotes/day); generic 5xx alerts suffice |
```

## Rationalizations to reject

| Excuse | Required response |
| --- | --- |
| "I noted the follow-up in `memory/`." | `memory/` holds durable facts, not mutable checklists; track checkpoints in `monitors/`. |
| "We decided not to monitor, so nothing to write." | Record `Status: not-monitored` with rationale so future sessions know it was settled. |
| "Zero failures so far — mark it `concluded`." | Respect sample-size and aging thresholds; mark `INCONCLUSIVE` and keep `active` until met. |
| "I updated `Trigger` prose; I'll bump `Next check` next time." | `agents monitor` sorts and filters by `Next check`; never leave a handled open row with a past `Next check`. |
| "Still not urgent — push `Next check` out again." | Log a `RESCHEDULED` entry with rationale; before a second consecutive reschedule without new facts, ask the user to run, re-scope, pause, or drop it. |
| "Put the one-off check script in `scripts/`." | Keep topic-specific probes in `monitors/<monitor-stem>/`; promote to `scripts/` only when generalized. |

## Red flags

- Time-bounded checks ("check next week", "after campaign ends") left only in
  prose or `memory/`.
- No `not-monitored` entry after explicitly concluding monitoring is unneeded.
- Open rows left with a past `Next check` after being checked, absorbed by
  another monitor, or deferred only in prose.
- Silent date-bumping in `monitors/index.md` without recording the missed
  checkpoint in `monitors/<monitor-stem>.md`.
- `PASS` declared on stale snapshots, missing timestamps, or vacuous zero-sample
  windows.
- Circular baselines (comparing live output against current HEAD instead of an
  independent pre-change baseline).
- Secrets, raw tokens, or unredacted customer identifiers stored in
  `monitors/<monitor-stem>/`.
