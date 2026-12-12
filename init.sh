#!/usr/bin/env bash
# Initialize a _ZOJ/ directory in the current project or at an external path.
# Usage:
#   bash init.sh                        # creates ./_ZOJ (EN templates)
#   bash init.sh --lang ru              # creates ./_ZOJ (RU templates)
#   bash init.sh --link ~/Notes/myproj  # creates _ZOJ in external dir and writes .zoj/link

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

if [ -n "$EXTERNAL_DIR" ]; then
  TARGET_PROJECT="${EXTERNAL_DIR/#\~/$HOME}"
  ZOJ_DIR="$TARGET_PROJECT/_ZOJ"
  mkdir -p "$ZOJ_DIR" ".zoj"
  if [ "$LANG_CODE" = "ru" ]; then
    JOURNAL_NAME="ЖУРНАЛ.md"
    DEBT_NAME="ДОЛГ.md"
  else
    JOURNAL_NAME="JOURNAL.md"
    DEBT_NAME="DEBT.md"
  fi
  [ -f "$ZOJ_DIR/$JOURNAL_NAME" ] || cp "$TPL_DIR/JOURNAL.md" "$ZOJ_DIR/$JOURNAL_NAME"
  [ -f "$ZOJ_DIR/$DEBT_NAME" ] || cp "$TPL_DIR/DEBT.md" "$ZOJ_DIR/$DEBT_NAME"
  cat > ".zoj/link" <<EOF
PROJECT_DIR=$EXTERNAL_DIR
JOURNAL=_ZOJ/$JOURNAL_NAME
EOF
  echo "[zoj] Initialized external memory at $ZOJ_DIR and linked via .zoj/link"
else
  ZOJ_DIR="./_ZOJ"
  mkdir -p "$ZOJ_DIR"
  if [ "$LANG_CODE" = "ru" ]; then
    JOURNAL_NAME="ЖУРНАЛ.md"
    DEBT_NAME="ДОЛГ.md"
  else
    JOURNAL_NAME="JOURNAL.md"
    DEBT_NAME="DEBT.md"
  fi
  [ -f "$ZOJ_DIR/$JOURNAL_NAME" ] || cp "$TPL_DIR/JOURNAL.md" "$ZOJ_DIR/$JOURNAL_NAME"
  [ -f "$ZOJ_DIR/$DEBT_NAME" ] || cp "$TPL_DIR/DEBT.md" "$ZOJ_DIR/$DEBT_NAME"
  echo "[zoj] Initialized local memory at $ZOJ_DIR"
fi
