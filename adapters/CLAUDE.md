# Project Workflow (ZOJ Harness)

This repository uses the **ZOJ** file-based harness (`TASK · REPORT · JOURNAL · DEBT`).

## Memory Location
- If `.zoj/link` exists, project memory lives at `PROJECT_DIR/_ZOJ/` (outside git).
- Otherwise, project memory lives in `./_ZOJ/`.

## Rules
1. **Start of session:** Read the latest entries in `JOURNAL.md` and check `DEBT.md`.
2. **Task execution:** Follow `TASK_<NNN>_<slug>.md` when present. Report facts, exact commands run, and rollback steps in `REPORT_<NNN>_<slug>.md`.
3. **End of task:** Append a new entry to the bottom of `JOURNAL.md` (never overwrite history):
   ```markdown
   ## YYYY-MM-DD HH:MM · <task-id or —> · <short title>
   2–3 lines: what changed, verification result, link to report.
   ```
4. **Safety:** Never delete files without backup/confirmation, never print secrets/tokens, and ask before pushing to public/prod remotes.
