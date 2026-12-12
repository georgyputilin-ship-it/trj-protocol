# trj-protocol

**Stop-hook enforcement & token-saving `Task · Report · Journal` protocol bridging chat planners and terminal coding agents.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Claude Code Hooks](https://img.shields.io/badge/Claude%20Code-SessionStart%20%2B%20Stop-orange.svg)](#quick-start)
[![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero%20(bash%20%2B%20python3)-brightgreen.svg)](#quick-start)

`trj-protocol` is a lightweight building block for AI-assisted development. Instead of burning tokens by pasting long histories or trusting prompts that agents ignore, it connects **chat planners** (Claude, Antigravity) and **terminal agents** (Claude Code, Cursor, Codex) through 3 plain Markdown contracts and a hard `Stop` hook.

---

## Why Use `trj-protocol`?

| Without `trj-protocol` | With `trj-protocol` |
|---|---|
| Re-explaining project context every session (~10k–20k tokens) | `SessionStart` injects only the last 15 lines of `JOURNAL.md` (~250 tokens) |
| Agents ignore *"please update memory.md"* prompts | `Stop` hook blocks exit (`exit 2`) if code changed without a `JOURNAL.md` entry |
| Chat planner forced to read huge diffs & terminal logs | Chat writes `TASK_NNN.md` and reads only `REPORT_NNN.md` |
| `memory-bank/` folders pollute `git log` | Optional `.trj/link` stores `_TRJ/` outside git (Obsidian, Drive, iCloud) |

---

## What It Looks Like in Your Terminal

**1. On `SessionStart`** — automatically injects recent history and snapshots `git status`:
```text
[trj] SessionStart 2026-12-12 14:25 · repo: /path/to/your-project
--- [trj] Recent journal entries (_TRJ/JOURNAL.md) ---
## 2026-12-12 14:20 · 001 · Auth client timeout & retry
Added 5s timeout and single 502/504 retry in src/auth/client.py. pytest passed (2/2).
--- [trj] End of recent journal ---
```

**2. On `Stop`** — if git files changed during the session and `JOURNAL.md` wasn't updated, exit is blocked:
```text
[trj] Repo has changes from this session, but JOURNAL.md was not updated.
Append an entry to _TRJ/JOURNAL.md (format: '## YYYY-MM-DD HH:MM · <task> · <summary>') before finishing.
(exit code 2)
```
*(Never blocks twice in a row via `stop_hook_active` check, so you can never get stuck.)*

---

## How the Loop Works

```mermaid
flowchart LR
    C["Chat Planner (Claude / Antigravity)"] -->|"1. Writes TASK_NNN.md"| T["Terminal Agent (CLI / IDE)"]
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

## Quick Start

### 1. Clone once
```bash
git clone https://github.com/georgyputilin-ship-it/trj-protocol.git ~/.trj-protocol
```

### 2. Initialize & wire hooks in 1 command
Inside your project repository:
```bash
bash ~/.trj-protocol/init.sh --hooks
```
This creates `./_TRJ/JOURNAL.md` and automatically wires `SessionStart` + `Stop` hooks into `.claude/settings.local.json`.

**Optional — keep `_TRJ/` outside git** (e.g. Obsidian, iCloud, Google Drive):
```bash
bash ~/.trj-protocol/init.sh --hooks --link ~/Notes/your-project
```

### 3. Add an agent adapter
Copy the matching file from [`adapters/`](./adapters):
- **Claude Code:** [`adapters/CLAUDE.md`](./adapters/CLAUDE.md)
- **Antigravity:** [`adapters/SKILL.md`](./adapters/SKILL.md)
- **Cursor / Codex / Universal:** [`adapters/AGENTS.md`](./adapters/AGENTS.md)

---

## Example

See [`examples/001-auth-timeout/`](./examples/001-auth-timeout) for a complete single-task cycle (`TASK_001` → `REPORT_001` → `JOURNAL.md`).

---

## License

[MIT](./LICENSE)
