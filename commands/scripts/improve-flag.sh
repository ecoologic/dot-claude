#!/usr/bin/env bash
# Flag a Claude Code session for the weekly ~/utils/improve review.
# Usage: improve-flag.sh <session-id>
# Errors print one line and exit 0: a non-zero exit aborts the whole command.
set -uo pipefail

session_id="${1:-}"
[[ -n "$session_id" ]] || { echo "usage: improve-flag.sh <session-id>"; exit 0; }
dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/tmp/improve"
flags="$dir/flags.txt"

mkdir -p "$dir" || { echo "Cannot create $dir"; exit 0; }
if ! grep -qxF -- "$session_id" "$flags" 2>/dev/null; then
  echo "$session_id" >>"$flags" || { echo "Cannot write $flags"; exit 0; }
fi
echo "Flagged $session_id for review"
