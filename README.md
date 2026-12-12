# zoj

**Zero-DB file-based harness & Stop-hook enforcement for AI coding agents.**

*Task · Report · Journal · Debt* — a lightweight protocol and shell-hook kit that stops AI agents (Claude Code, Antigravity, Cursor, Codex) from losing context between sessions, skipping verification, or closing work without leaving an audit trail.

> [Русская версия (README.ru.md)](./README.ru.md) · *"ЗОЖ" — здоровый образ жизни для AI-агентов.*

---

## Why `zoj`?

Most AI memory setups either:
- Rely on polite prompt instructions (*"please remember to update memory.md"* — which agents quietly ignore), or
- Require heavy MCP servers, vector databases, or commit-polluting files inside your git repo.

**`zoj` solves this with two simple ideas:**
1. **4 plain Markdown contracts** (`TASK`, `REPORT`, `JOURNAL`, `DEBT`) that separate orchestration from execution.
2. **Hard lifecycle hooks (`SessionStart` + `Stop`)**: if the agent modified files in your git repo during a session and didn't append to `JOURNAL.md`, the `Stop` hook blocks exit (`exit 2`) until it logs what it did.

---

## How the Loop Works

```mermaid
flowchart LR
    U["User / Owner"] -->|"Goal & approval"| O["Orchestrator (Chat / Planner)"]
    O -->|"Writes TASK_NNN.md"| E["Executor (Claude Code / Agent)"]
    E -->|"Edits code & runs tests"| R["Writes REPORT_NNN.md"]
    R -->|"Appends summary"| J["JOURNAL.md (append-only)"]
    R -->|"Logs deferred work"| D["DEBT.md"]
    J -->|"Loaded on next SessionStart"| O
```

| File | Role | Rule |
|---|---|---|
| `TASK_<NNN>_<slug>.md` | What to do, acceptance criteria, constraints | Written by orchestrator/user before execution |
| `REPORT_<NNN>_<slug>.md` | Changed files, exact test output, rollback command | Written by executor; facts & command output only |
| `JOURNAL.md` | Append-only chronological project log | Never overwritten; loaded on `SessionStart` |
| `DEBT.md` | Deferred tasks, tech debt, follow-up ideas | Prevents context loss across sessions |

---

## Memory Outside Git (Optional, Recommended)

Unlike in-repo `memory-bank/` setups that clutter `git log`, `zoj` supports keeping `_ZOJ/` **outside** your code repository (e.g., in iCloud, Google Drive, Dropbox, or an Obsidian vault) via a tiny `.zoj/link` pointer:

```ini
PROJECT_DIR=~/Notes/my-project
JOURNAL=_ZOJ/JOURNAL.md
```

- Your git history stays clean.
- Both your local CLI agent and cloud/web chat agents can read the exact same `_ZOJ/` folder.
- Prefer keeping everything in one repo? Just omit `--link` and `_ZOJ/` lives locally in your project root.

---

## Quick Start (30 Seconds)

### 1. Clone `zoj`
```bash
git clone https://github.com/<your-username>/zoj.git ~/code/zoj
```

### 2. Initialize `_ZOJ/` in your project
Local `_ZOJ/` inside the repo:
```bash
cd /path/to/your-project
bash ~/code/zoj/init.sh
```
Or keep `_ZOJ/` outside git (e.g., in Obsidian / Drive / Notes):
```bash
bash ~/code/zoj/init.sh --link ~/Notes/your-project
```
*(Pass `--lang ru` for Russian templates: `ЗАДАЧА`, `ОТЧЁТ`, `ЖУРНАЛ`, `ДОЛГ`.)*

### 3. Add an agent adapter
Pick the one for your tool from [`adapters/`](./adapters):
- **Antigravity:** copy [`adapters/SKILL.md`](./adapters/SKILL.md) to your skills directory.
- **Claude Code:** copy [`adapters/CLAUDE.md`](./adapters/CLAUDE.md) into your project's `CLAUDE.md`.
- **Cursor / Codex / Universal:** copy [`adapters/AGENTS.md`](./adapters/AGENTS.md) into your project's `AGENTS.md`.

### 4. Enable `SessionStart` + `Stop` hooks (Claude Code)
Merge [`hooks/settings.json.example`](./hooks/settings.json.example) into `.claude/settings.local.json` and point the paths to `~/code/zoj/hooks/`:
- `session_start.sh` injects the last 15 lines of `JOURNAL.md` and snapshots `HEAD` + `git status`.
- `stop_check.sh` blocks session exit (`exit 2`) if code changed during the session without a `JOURNAL.md` update (never blocks twice in a row so you can't get stuck).

---

## Example

See [`examples/001-auth-timeout/`](./examples/001-auth-timeout) for a complete single-task cycle (`TASK_001` → `REPORT_001` → `JOURNAL.md` + `DEBT.md`).

---

## License

[MIT](./LICENSE)
