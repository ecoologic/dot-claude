#!/usr/bin/env bash
# Copy the plan file path of a Claude Code session to the clipboard and print it.
# Usage: plan-path.sh <session-id>
set -euo pipefail

session_id="${1:?usage: plan-path.sh <session-id>}"
claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

transcript=$(find "$claude_dir/projects" -maxdepth 2 -name "$session_id.jsonl" -print -quit)
if [[ -z "$transcript" ]]; then
  echo "No transcript for session $session_id"
  exit 0
fi

# Claude Code tags transcript entries with the plan slug once the session has a plan
slug=$(jq -r 'select(.slug) | .slug' "$transcript" | tail -1)
if [[ -z "$slug" ]]; then
  echo "No plan in this session"
  exit 0
fi

plan="$claude_dir/plans/$slug.md"
if [[ ! -f "$plan" ]]; then
  echo "No plan file for slug $slug"
  exit 0
fi
printf '%s' "$plan" | pbcopy
echo "$plan"
