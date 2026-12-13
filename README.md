# trj-protocol

**Orchestrate multiple terminal agents from one chat — stop losing context, stop copy-pasting, and save tokens with every task.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Claude Code Hooks](https://img.shields.io/badge/Claude%20Code-SessionStart%20%2B%20Stop-orange.svg)](#quick-start)
[![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero%20(bash%20%2B%20python3)-brightgreen.svg)](#quick-start)

![trj-protocol architecture](./assets/blueprint.png)

`trj-protocol` (`Task · Report · Journal`) is a lightweight **project-control building block** for building your own agent harness. It bridges **one chat orchestrator** (Claude, Antigravity) with **multiple parallel terminal agents** (Claude Code, Cursor, Codex) through 3 plain Markdown contracts and a hard `Stop` hook.

Built for **project-minded vibe coders** and solo builders who want structured, compound progress instead of fighting context compaction.

---

## Why `trj-protocol` Beats Auto-Compaction & Heavy RAG

Built-in memory and auto-compaction in Claude, Cursor, or Antigravity summarize your chat when the window fills up. Meanwhile, setting up **RAG (vector DBs, embeddings, chunking)** for coding workflows adds heavy infrastructure and only gives *probabilistic* search over old text—without enforcing execution discipline.

**`trj-protocol` takes a deterministic, zero-RAG approach:** all agents share **one live place** of tasks, execution reports, and a chronological journal—so multiple agents coordinate **in real time** without RAG or copy-pasting.

| Heavy RAG / Auto-Compaction | `trj-protocol` |
|---|---|
| Probabilistic vector search or lossy compaction | **Deterministic coordination:** one shared place for active `TASK`s, `REPORT`s, and `JOURNAL.md` history |
| Needs vector DBs, embeddings, or MCP servers | **No RAG needed:** 3 plain Markdown contracts + 2 bash hooks, instant cross-agent handoff |
| Constant copy-pasting between chat and terminal windows | **Zero copy-paste:** just say *"run TASK_002"* or *"check REPORT_001"* — every agent reads `_TRJ/` |
| One agent per chat, messy parallel runs | **1 Orchestrator → N Terminals:** link multiple parallel agents in real time through one shared task/report bus |
| Token cost spikes on every new session (re-explaining history) | **Token-saving by design:** `SessionStart` loads only the active context and recent `JOURNAL.md` tail |
| Agents ignore *"please update memory.md"* prompts | **Hard `Stop` hook (`exit 2`):** blocks exit if code changed without updating `JOURNAL.md` |
| `memory-bank/` folders pollute `git log` | **Clean git:** optional `.trj/link` stores `_TRJ/` outside git (Obsidian, Drive, iCloud) |

---

## Multi-Terminal Architecture (1 Orchestrator → N Agents)

```mermaid
flowchart LR
    O["1 Chat Orchestrator<br/>(Claude / Antigravity)"] -->|"TASK_001..003"| A1["Terminal Agent 1"]
    O -->|"TASK_002"| A2["Terminal Agent 2"]
    O -->|"TASK_003"| A3["Terminal Agent 3"]

    A1 -->|"REPORT_001"| O
    A2 -->|"REPORT_002"| O
    A3 -->|"REPORT_003"| O

    A1 --> J[("JOURNAL.md<br/>Shared Cross-Agent Log")]
    A2 --> J
    A3 --> J

    J -.->|"Stop-hook (exit 2)<br/>blocks exit if unlogged"| A1
    J -->|"SessionStart tail (15 lines)<br/>No copy-paste"| O
```

You don't need a heavy enterprise framework. `trj-protocol` gives you the core **Task → Report → Journal** spine so you can assemble your own personal harness around any CLI/IDE agent.

---

## What It Looks Like in Your Terminal

**1. On `SessionStart`** — injects only the latest journal entries and snapshots `git status`:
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

## For Your AI Agent (Zero-Fluff JSON)

If you want your AI agent to pick this up immediately without reading the whole page, pass this JSON (or point it to [`trj.json`](./trj.json) / [`llms.txt`](./llms.txt)):

```json
{
  "tool": "trj-protocol",
  "purpose": "Task-Report-Journal loop + Stop-hook (exit 2) for chat-to-terminal agent orchestration",
  "repo": "https://github.com/georgyputilin-ship-it/trj-protocol",
  "manifest": "trj.json",
  "install": "git clone https://github.com/georgyputilin-ship-it/trj-protocol.git ~/.trj-protocol && bash ~/.trj-protocol/init.sh --hooks"
}
```

---

## License

[MIT](./LICENSE)
