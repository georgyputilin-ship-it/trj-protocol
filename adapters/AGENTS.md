# AGENTS.md — ZOJ Harness

Follow the **ZOJ** protocol (`Task · Report · Journal + Debt`) for persistent cross-session memory:

1. **Read context first:** Check `_ZOJ/JOURNAL.md` (or the external path in `.zoj/link`) and `_ZOJ/DEBT.md` before editing code.
2. **Verify, don't guess:** Record exact test/check commands and outputs in `_ZOJ/REPORT_<NNN>_<slug>.md` along with rollback instructions.
3. **Log every completed task:** Append to the bottom of `_ZOJ/JOURNAL.md`:
   `## YYYY-MM-DD HH:MM · <task-id or —> · <short title>`
4. **Defer cleanly:** Put out-of-scope follow-ups into `_ZOJ/DEBT.md` instead of losing them in chat history.
5. **Confirm high-risk actions:** Ask before deleting files, modifying secrets/configs, or pushing to production/public remotes.
