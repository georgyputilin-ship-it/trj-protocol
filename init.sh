#!/usr/bin/env bash
# Initialize a _TRJ/ directory in the current project or at an external path.
# Usage:
#   bash init.sh                        # creates ./_TRJ (EN templates)
#   bash init.sh --lang ru              # creates ./_TRJ (RU templates)
#   bash init.sh --link ~/Notes/myproj  # creates _TRJ in external dir and writes .trj/link

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LANG_CODE="en"
EXTERNAL_DIR=""

while [ $# -gt 0 ]; do
  case "$1" in
    --lang)
      LANG_CODE="${2:-en}"
      shift 2
      ;;
    --link)
      EXTERNAL_DIR="${2:-}"
      shift 2
      ;;
    -h|--help)
      echo "Usage: bash init.sh [--lang en|ru] [--link <external-project-dir>]"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

if [ "$LANG_CODE" != "en" ] && [ "$LANG_CODE" != "ru" ]; then
  echo "Unsupported --lang: $LANG_CODE (use 'en' or 'ru')" >&2
  exit 1
fi

TPL_DIR="$SCRIPT_DIR/templates/$LANG_CODE"

if [ "$LANG_CODE" = "ru" ]; then
  JOURNAL_NAME="ЖУРНАЛ.md"
else
  JOURNAL_NAME="JOURNAL.md"
fi

if [ -n "$EXTERNAL_DIR" ]; then
  TARGET_PROJECT="${EXTERNAL_DIR/#\~/$HOME}"
  TRJ_DIR="$TARGET_PROJECT/_TRJ"
  mkdir -p "$TRJ_DIR" ".trj"
  [ -f "$TRJ_DIR/$JOURNAL_NAME" ] || cp "$TPL_DIR/JOURNAL.md" "$TRJ_DIR/$JOURNAL_NAME"
  cat > ".trj/link" <<EOF
PROJECT_DIR=$EXTERNAL_DIR
JOURNAL=_TRJ/$JOURNAL_NAME
EOF
  echo "[trj] Initialized external memory at $TRJ_DIR and linked via .trj/link"
else
  TRJ_DIR="./_TRJ"
  mkdir -p "$TRJ_DIR"
  [ -f "$TRJ_DIR/$JOURNAL_NAME" ] || cp "$TPL_DIR/JOURNAL.md" "$TRJ_DIR/$JOURNAL_NAME"
  echo "[trj] Initialized local memory at $TRJ_DIR"
fi
