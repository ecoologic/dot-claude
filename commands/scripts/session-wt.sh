#!/usr/bin/env bash
# Print the worktree path /wt stored for a Claude Code session.
# Without a stored path, falls back to the worktree of the current folder: sessions started in a worktree skip /wt.
# Refuses the main worktree and the default branch: /code-review --fix must never touch main.
# Usage: session-wt.sh <session-id>
# Exit 1 with one line on stdout when there is no valid worktree.
set -euo pipefail

session_id="${1:?usage: session-wt.sh <session-id>}"
store="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/tmp/wt/$session_id"

fail() {
  echo "$1"
  exit 1
}

if [[ -f "$store" ]]; then
  wt=$(<"$store")
  hint=""
else
  wt=$(git rev-parse --show-toplevel 2>/dev/null) || fail "No worktree for this session: run /wt first"
  hint=": run /wt first"
fi
[[ -d "$wt" ]] || fail "Worktree is gone: $wt"

git_dir=$(git -C "$wt" rev-parse --path-format=absolute --git-dir 2>/dev/null) || fail "Not a git worktree: $wt"
common_dir=$(git -C "$wt" rev-parse --path-format=absolute --git-common-dir)
[[ "$git_dir" != "$common_dir" ]] || fail "Refused: $wt is the main repo$hint"

branch=$(git -C "$wt" branch --show-current)
default=$(git -C "$wt" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/main)
default="${default#origin/}"
[[ -n "$branch" && "$branch" != "$default" ]] || fail "Refused: $wt is on ${branch:-a detached HEAD}$hint"

echo "$wt"
