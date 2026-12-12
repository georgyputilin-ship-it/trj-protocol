#!/usr/bin/env bash
# Initialize _TRJ/ memory and optionally wire Claude Code hooks in one command.
# Usage:
#   bash init.sh                        # creates ./_TRJ/JOURNAL.md
#   bash init.sh --hooks                # also wires SessionStart/Stop hooks in .claude/settings.local.json
#   bash init.sh --link ~/Notes/myproj  # stores _TRJ/ externally and links via .trj/link

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXTERNAL_DIR=""
INSTALL_HOOKS=0

while [ $# -gt 0 ]; do
  case "$1" in
    --hooks)
      INSTALL_HOOKS=1
      shift
      ;;
    --link)
      EXTERNAL_DIR="${2:-}"
      shift 2
      ;;
    -h|--help)
      echo "Usage: bash init.sh [--hooks] [--link <external-project-dir>]"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

TPL_DIR="$SCRIPT_DIR/templates/en"

if [ -n "$EXTERNAL_DIR" ]; then
  TARGET_PROJECT="${EXTERNAL_DIR/#\~/$HOME}"
  TRJ_DIR="$TARGET_PROJECT/_TRJ"
  mkdir -p "$TRJ_DIR" ".trj"
  [ -f "$TRJ_DIR/JOURNAL.md" ] || cp "$TPL_DIR/JOURNAL.md" "$TRJ_DIR/JOURNAL.md"
  cat > ".trj/link" <<EOF
PROJECT_DIR=$EXTERNAL_DIR
JOURNAL=_TRJ/JOURNAL.md
EOF
  echo "[trj] Initialized external memory at $TRJ_DIR and linked via .trj/link"
else
  TRJ_DIR="./_TRJ"
  mkdir -p "$TRJ_DIR"
  [ -f "$TRJ_DIR/JOURNAL.md" ] || cp "$TPL_DIR/JOURNAL.md" "$TRJ_DIR/JOURNAL.md"
  echo "[trj] Initialized local memory at $TRJ_DIR"
fi

if [ "$INSTALL_HOOKS" -eq 1 ]; then
  mkdir -p ".claude"
  SETTINGS_FILE=".claude/settings.local.json"
  python3 - "$SETTINGS_FILE" "$SCRIPT_DIR" <<'PY'
import json, os, sys

settings_path, script_dir = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(settings_path):
    with open(settings_path, "r", encoding="utf-8") as f:
        content = f.read().strip()
        if content:
            data = json.loads(content)

hooks = data.setdefault("hooks", {})
hooks["SessionStart"] = [{"hooks": [{"type": "command", "command": f"bash {script_dir}/hooks/session_start.sh"}]}]
hooks["Stop"] = [{"hooks": [{"type": "command", "command": f"bash {script_dir}/hooks/stop_check.sh"}]}]

with open(settings_path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
  echo "[trj] Wired SessionStart and Stop hooks in $SETTINGS_FILE"
fi
