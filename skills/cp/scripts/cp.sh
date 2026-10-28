#!/usr/bin/env bash
# Copy one line for a Claude Code session to the clipboard and print it.
# Usage: cp.sh <session-id> <plan|wt|gh|br>
set -euo pipefail

session_id="${1:?usage: cp.sh <session-id> <plan|wt|gh|br>}"
mode="${2:-}"
claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
scripts_dir="$(dirname "$0")"

# Errors print one line and exit 0: a non-zero exit aborts the whole skill
fail() {
  echo "$1"
  exit 0
}

tilde() {
  local path="$1"
  [[ "$path" == "$HOME"/* ]] && path="~${path#"$HOME"}"
  printf '%s' "$path"
}

plan_line() {
  local transcript slug plan
  transcript=$(find "$claude_dir/projects" -maxdepth 2 -name "$session_id.jsonl" -print -quit)
  [[ -n "$transcript" ]] || fail "No transcript for session $session_id"
  # Claude Code tags transcript entries with the plan slug once the session has a plan
  slug=$(jq -r 'select(.slug) | .slug' "$transcript" | tail -1)
  [[ -n "$slug" ]] || fail "No plan in this session"
  plan="$claude_dir/plans/$slug.md"
  [[ -f "$plan" ]] || fail "No plan file for slug $slug"
  line="code $(tilde "$plan")"
}

load_worktree() {
  wt=$("$scripts_dir/session-wt.sh" "$session_id") || fail "$wt"
}

case "$mode" in
  plan)
    plan_line
    ;;
  wt)
    load_worktree
    line=$(tilde "$wt")
    ;;
  gh)
    load_worktree
    line=$(cd "$wt" && gh pr view --json url -q .url 2>/dev/null) || fail "No PR for the branch in $(tilde "$wt")"
    ;;
  br)
    load_worktree
    line=$(git -C "$wt" branch --show-current)
    ;;
  *)
    fail "Usage: /cp <plan|wt|gh|br>"
    ;;
esac

printf '%s' "$line" | pbcopy
echo "$line"
