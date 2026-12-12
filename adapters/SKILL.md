---
name: zoj
description: >-
  File-based project memory and execution harness (Task · Report · Journal + Debt).
  Use when starting work on a project, writing a task spec, submitting a report,
  or logging completed work to JOURNAL.md.
---

# ZOJ Harness (Task · Report · Journal + Debt)

## Structure (`_ZOJ/`)
- `JOURNAL.md` — append-only chronological log (`## YYYY-MM-DD HH:MM · <task> · <title>` + 2–3 lines summary). Never delete past entries.
- `DEBT.md` — deferred work, tech debt, and follow-up ideas.
- `TASK_<NNN>_<slug>.md` — orchestrator spec (Goal, Steps, Acceptance Criteria, Constraints).
- `REPORT_<NNN>_<slug>.md` — executor report (Done, Verification commands & output, Rollback, Open Questions).

## Workflow
1. **Before starting:** Read `_ZOJ/JOURNAL.md` (at least the last entries) and `_ZOJ/DEBT.md`. If `.zoj/link` exists, resolve the external `_ZOJ/` path from `PROJECT_DIR`.
2. **During work:** Execute the task in `TASK_*.md` (or user request), verify with real commands/tests, and write `REPORT_*.md`.
3. **Before finishing:** Append a summary entry to the bottom of `JOURNAL.md` and update `DEBT.md` if anything was deferred.
4. **Safety gate:** Always ask explicit confirmation before deleting files, accessing/printing secrets or credentials, or pushing to prod/public remotes.
