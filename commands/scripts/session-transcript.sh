#!/usr/bin/env bash
# Print the absolute path of a Claude Code session transcript (.jsonl).
# Usage: session-transcript.sh <session-id>
# Exit 1 with one line on stdout when no transcript exists.
set -euo pipefail

session_id="${1:?usage: session-transcript.sh <session-id>}"
claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

transcript=$(find "$claude_dir/projects" -maxdepth 2 -name "$session_id.jsonl" -print -quit)
if [[ -z "$transcript" ]]; then
  echo "No transcript for session $session_id"
  exit 1
fi
echo "$transcript"
