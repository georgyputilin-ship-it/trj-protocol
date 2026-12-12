---
name: trj-protocol
description: >-
  Minimal file protocol (Task · Report · Journal) for coordinating chat planners
  and terminal coding agents while saving tokens and preserving project state.
---

# TRJ Protocol (Task · Report · Journal)

## Structure (`_TRJ/`)
- `TASK_<NNN>_<slug>.md` — orchestrator spec (Goal, Steps, Acceptance Criteria, Constraints).
- `REPORT_<NNN>_<slug>.md` — executor report (Changed files, exact verification output, Rollback).
- `JOURNAL.md` — append-only chronological log (`## YYYY-MM-DD HH:MM · <task> · <title>` + 2–3 lines summary). Never delete past entries.

## Workflow
1. **Before starting:** Read the latest entries in `_TRJ/JOURNAL.md` (or resolve `PROJECT_DIR` from `.trj/link`).
2. **During work:** Execute the spec in `TASK_*.md`, verify with real commands/tests, and write `REPORT_*.md`.
3. **Before finishing:** Append a 2–3 line summary to the bottom of `JOURNAL.md`.
4. **Safety gate:** Ask explicit confirmation before deleting files, accessing/printing secrets, or pushing to prod/public remotes.
