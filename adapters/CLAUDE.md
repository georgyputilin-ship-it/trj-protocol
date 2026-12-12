# Project Workflow (TRJ Protocol)

This repository uses **trj-protocol** (`TASK · REPORT · JOURNAL`) to bridge chat planning and terminal execution without wasting tokens.

## Memory Location
- If `.trj/link` exists, `_TRJ/` lives at `PROJECT_DIR/_TRJ/` (outside git).
- Otherwise, `_TRJ/` lives in `./_TRJ/`.

## Rules
1. **Start of session:** Read the latest entries in `JOURNAL.md` and the active `TASK_*.md`.
2. **Task execution:** Report facts, exact commands run, and rollback steps in `REPORT_<NNN>_<slug>.md`.
3. **End of task:** Append a short entry to the bottom of `JOURNAL.md` (never overwrite history):
   ```markdown
   ## YYYY-MM-DD HH:MM · <task-id or —> · <short title>
   2–3 lines: what changed, verification result, link to report.
   ```
4. **Safety:** Ask before deleting files, touching secrets/tokens, or pushing to public/prod remotes.
