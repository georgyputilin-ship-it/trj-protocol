# AGENTS.md — TRJ Protocol

Follow **trj-protocol** (`Task · Report · Journal`) for token-efficient cross-session continuity:

1. **Read context first:** Check `_TRJ/JOURNAL.md` (or the external path in `.trj/link`) before editing code.
2. **Verify, don't guess:** Record exact test commands and outputs in `_TRJ/REPORT_<NNN>_<slug>.md` along with rollback steps.
3. **Log every completed task:** Append to the bottom of `_TRJ/JOURNAL.md`:
   `## YYYY-MM-DD HH:MM · <task-id or —> · <short title>`
4. **Confirm high-risk actions:** Ask before deleting files, modifying secrets/configs, or pushing to production/public remotes.
