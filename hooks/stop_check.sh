#!/usr/bin/env bash
# trj-protocol Stop hook
# Blocks session exit (exit 2) if git repo changed during the session
# but JOURNAL.md was not updated. Never blocks twice in a row.

set -u

INPUT=$(cat)
read -r SID ACTIVE <<<"$(printf '%s' "$INPUT" | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d.get("session_id","default"), str(d.get("stop_hook_active",False)).lower())' 2>/dev/null || echo "default false")"
[ "$ACTIVE" = "true" ] && exit 0

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/trj"
SID=${SID:-default}

[ -f "$CACHE_DIR/start_$SID" ] && [ -f "$CACHE_DIR/journal_$SID" ] || exit 0

DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
START=$(cat "$CACHE_DIR/start_$SID")
JOURNAL_PATH=$(cat "$CACHE_DIR/journal_$SID")

CHANGED=0
H0=$(cat "$CACHE_DIR/head_$SID" 2>/dev/null || true)
H1=$(git -C "$DIR" rev-parse HEAD 2>/dev/null || true)
[ -n "$H0" ] && [ "$H0" != "$H1" ] && CHANGED=1

S0=$(cat "$CACHE_DIR/st_$SID" 2>/dev/null || true)
S1=$(git -C "$DIR" status --porcelain 2>/dev/null | shasum | cut -c1-40 || true)
[ -n "$S0" ] && [ "$S0" != "$S1" ] && CHANGED=1

[ "$CHANGED" -eq 0 ] && exit 0

if [ -f "$JOURNAL_PATH" ]; then
  MTIME=$(python3 -c "import os,sys; print(int(os.path.getmtime(sys.argv[1])))" "$JOURNAL_PATH" 2>/dev/null || echo 0)
  [ "$MTIME" -ge "$START" ] && exit 0
fi

echo "[trj] Repo has changes from this session, but JOURNAL.md was not updated. Append an entry to $JOURNAL_PATH (format: '## YYYY-MM-DD HH:MM · <task> · <summary>') before finishing." >&2
exit 2
