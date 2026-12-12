#!/usr/bin/env bash
# trj-protocol SessionStart hook
# Loads the tail of JOURNAL.md into agent context and snapshots git state.
# Always exits 0 (non-blocking).

set -u

INPUT=$(cat)
SID=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("session_id","default"))' 2>/dev/null || echo "default")
SID=${SID:-default}

DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/trj"
mkdir -p "$CACHE_DIR"

# Resolve journal path: .trj/link -> .claude/project_link -> local _TRJ/
LINK_FILE=""
if [ -f "$DIR/.trj/link" ]; then
  LINK_FILE="$DIR/.trj/link"
elif [ -f "$DIR/.claude/project_link" ]; then
  LINK_FILE="$DIR/.claude/project_link"
fi

JOURNAL_PATH=""
if [ -n "$LINK_FILE" ]; then
  PROJECT_DIR=$(grep '^PROJECT_DIR=' "$LINK_FILE" | cut -d= -f2- | head -n1)
  JOURNAL_REL=$(grep '^JOURNAL=' "$LINK_FILE" | cut -d= -f2- | head -n1)
  PROJECT_DIR="${PROJECT_DIR/#\~/$HOME}"
  if [ -n "$JOURNAL_REL" ]; then
    case "$JOURNAL_REL" in
      /*) JOURNAL_PATH="$JOURNAL_REL" ;;
      "~"*) JOURNAL_PATH="${JOURNAL_REL/#\~/$HOME}" ;;
      *) JOURNAL_PATH="$PROJECT_DIR/$JOURNAL_REL" ;;
    esac
  elif [ -f "$PROJECT_DIR/_TRJ/JOURNAL.md" ]; then
    JOURNAL_PATH="$PROJECT_DIR/_TRJ/JOURNAL.md"
  elif [ -f "$PROJECT_DIR/_TRJ/ЖУРНАЛ.md" ]; then
    JOURNAL_PATH="$PROJECT_DIR/_TRJ/ЖУРНАЛ.md"
  fi
else
  if [ -f "$DIR/_TRJ/JOURNAL.md" ]; then
    JOURNAL_PATH="$DIR/_TRJ/JOURNAL.md"
  elif [ -f "$DIR/_TRJ/ЖУРНАЛ.md" ]; then
    JOURNAL_PATH="$DIR/_TRJ/ЖУРНАЛ.md"
  fi
fi

date +%s > "$CACHE_DIR/start_$SID"
git -C "$DIR" rev-parse HEAD > "$CACHE_DIR/head_$SID" 2>/dev/null || true
git -C "$DIR" status --porcelain 2>/dev/null | shasum | cut -c1-40 > "$CACHE_DIR/st_$SID" || true

echo "[trj] SessionStart $(date '+%Y-%m-%d %H:%M') · repo: $DIR"

if [ -z "$JOURNAL_PATH" ]; then
  echo "[trj] No _TRJ/JOURNAL.md or .trj/link found. Run init.sh to set up."
  exit 0
fi

echo "$JOURNAL_PATH" > "$CACHE_DIR/journal_$SID"

if [ -f "$JOURNAL_PATH" ]; then
  echo "--- [trj] Recent journal entries ($JOURNAL_PATH) ---"
  tail -n 15 "$JOURNAL_PATH"
  echo "--- [trj] End of recent journal ---"
else
  echo "[trj] Warning: journal file not found at $JOURNAL_PATH"
fi

exit 0
