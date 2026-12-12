# trj-protocol

**Task · Report · Journal — minimal file protocol & Stop-hook bridging chat planners (Claude, Antigravity) and terminal coding agents to save tokens.**

> [Русская версия (README.ru.md)](./README.ru.md)

`trj-protocol` is not another bloated agent framework. It is a single, lightweight **project-control building block** (3 plain Markdown files + 2 shell hooks) designed to coordinate **chat-based planners** and **terminal coding agents** without burning your context window.

---

## What Problem It Solves (and Why It Saves Tokens)

When you plan in a chat (Antigravity, Claude) and execute in terminal agents (Claude Code, Cursor, Codex), two things go wrong:
1. **Token waste:** You paste long context into the terminal, or ask the chat to read huge diffs and terminal logs.
2. **Broken continuity:** Terminal agents finish work without leaving a structured trail, or forget what happened two sessions ago.

**`trj-protocol` fixes both with 3 contracts and a hard `Stop` hook:**
- **Save tokens in chat:** The planner writes a concise `TASK_NNN.md` and only reads `REPORT_NNN.md` + the tail of `JOURNAL.md` — never raw terminal noise.
- **Save tokens in terminal:** On `SessionStart`, the hook injects only the **last 15 lines** of `JOURNAL.md` plus the active `TASK_NNN.md`.
- **Enforce accountability (`exit 2`):** If the terminal agent modified files in git during the session but did not update `JOURNAL.md`, the `Stop` hook blocks exit until it logs what it did.
- **Clean git history:** Store `_TRJ/` outside your code repository (Obsidian, Drive, iCloud) via `.trj/link` so both chat and terminal agents see the exact same project track without polluting `git log`.

---

## How the Protocol Works

```mermaid
flowchart LR
    C["Chat Planner (Antigravity / Claude)"] -->|"1. Writes TASK_NNN.md"| T["Terminal Agent (CLI / IDE)"]
    T -->|"2. Edits code & runs tests"| R["3. Writes REPORT_NNN.md"]
    R -->|"4. Appends 2-3 lines"| J["JOURNAL.md (append-only)"]
    J -->|"5. Tail loaded on SessionStart"| C
```

| File | Purpose | Rule |
|---|---|---|
| `TASK_<NNN>_<slug>.md` | Goal, steps, acceptance criteria, constraints | Written by the chat planner before execution |
| `REPORT_<NNN>_<slug>.md` | Changed files, exact command/test output, rollback | Written by the terminal agent; facts only |
| `JOURNAL.md` | Append-only chronological project track | Never overwritten; tail auto-loaded on `SessionStart` |

---

## Quick Start (30 Seconds)

### 1. Clone `trj-protocol`
```bash
git clone https://github.com/georgyputilin-ship-it/trj-protocol.git ~/code/trj-protocol
```

### 2. Initialize `_TRJ/` in your project
Local `_TRJ/` inside the repo:
```bash
cd /path/to/your-project
bash ~/code/trj-protocol/init.sh
```
Or keep `_TRJ/` outside git (e.g., in Notes / Obsidian / Drive):
```bash
bash ~/code/trj-protocol/init.sh --link ~/Notes/your-project
```
*(Pass `--lang ru` for Russian templates: `ЗАДАЧА`, `ОТЧЁТ`, `ЖУРНАЛ`.)*

### 3. Add an agent adapter
Copy the matching adapter from [`adapters/`](./adapters):
- **Antigravity:** [`adapters/SKILL.md`](./adapters/SKILL.md)
- **Claude Code:** [`adapters/CLAUDE.md`](./adapters/CLAUDE.md)
- **Cursor / Codex / Universal:** [`adapters/AGENTS.md`](./adapters/AGENTS.md)

### 4. Enable `SessionStart` + `Stop` hooks (Claude Code)
Merge [`hooks/settings.json.example`](./hooks/settings.json.example) into `.claude/settings.local.json` and point the paths to `~/code/trj-protocol/hooks/`:
- `session_start.sh` loads the last 15 lines of `JOURNAL.md` and snapshots `HEAD` + `git status`.
- `stop_check.sh` blocks session exit (`exit 2`) if code changed without a `JOURNAL.md` update (never blocks twice in a row).

---

## Example

See [`examples/001-auth-timeout/`](./examples/001-auth-timeout) for a complete single-task cycle (`TASK_001` → `REPORT_001` → `JOURNAL.md`).

---

## License

[MIT](./LICENSE)
