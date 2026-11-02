#!/usr/bin/env bash
# Print the worktree path of a Claude Code session. Sources, first hit wins:
#   1. The path /wt stored for the session
#   2. The current folder, when it is a linked worktree: sessions started in a worktree skip /wt
#   3. The session transcript: the one linked worktree of the current repo that its tool calls name.
#      Commands that follow wt.md's text via Read (eg /a-implement) can skip the store step
# Refuses the main worktree and the default branch: /code-review --fix must never touch main.
# Usage: session-wt.sh <session-id>
# Exit 1 with one line on stdout when there is no valid worktree.
set -euo pipefail

session_id="${1:?usage: session-wt.sh <session-id>}"
claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
store="$claude_dir/tmp/wt/$session_id"

fail() {
  echo "$1"
  exit 1
}

is_linked_worktree() {
  local git_dir common_dir
  git_dir=$(git -C "$1" rev-parse --path-format=absolute --git-dir 2>/dev/null) || return 1
  common_dir=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir)
  [[ "$git_dir" != "$common_dir" ]]
}

# The linked worktrees of the current repo that this session's tool calls name
transcript_worktrees() {
  local transcript inputs wt pattern
  transcript=$(find "$claude_dir/projects" -maxdepth 2 -name "$session_id.jsonl" -print -quit)
  [[ -n "$transcript" ]] || return 0
  inputs=$(jq -r 'select(.type == "assistant") | .message.content[]?
    | select(.type == "tool_use") | .input | tostring' "$transcript")
  # Skip the first entry: git lists the main worktree first
  git worktree list --porcelain | sed -n 's/^worktree //p' | tail -n +2 | while IFS= read -r wt; do
    # Escape regex characters, and end on a non-path character: product--a must not match product--ab
    pattern="$(printf '%s' "$wt" | sed 's/[][\.*^$+?(){}|]/\\&/g')([^A-Za-z0-9._-]|$)"
    if grep -qE "$pattern" <<<"$inputs"; then echo "$wt"; fi
  done
}

if [[ -f "$store" ]]; then
  wt=$(<"$store")
else
  wt=$(git rev-parse --show-toplevel 2>/dev/null) || fail "No worktree for this session: run /wt first"
  if ! is_linked_worktree "$wt"; then
    candidates=$(transcript_worktrees)
    case "$(grep -c . <<<"$candidates" || true)" in
      0) fail "Refused: $wt is the main repo: run /wt first" ;;
      1) wt="$candidates" ;;
      *) fail "Several worktrees in this session, run /wt <branch> to pick one: $(paste -sd ' ' - <<<"$candidates")" ;;
    esac
  fi
fi
[[ -d "$wt" ]] || fail "Worktree is gone: $wt"
git -C "$wt" rev-parse --git-dir >/dev/null 2>&1 || fail "Not a git worktree: $wt"
is_linked_worktree "$wt" || fail "Refused: $wt is the main repo"

branch=$(git -C "$wt" branch --show-current)
default=$(git -C "$wt" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/main)
default="${default#origin/}"
[[ -n "$branch" && "$branch" != "$default" ]] || fail "Refused: $wt is on ${branch:-a detached HEAD}"

echo "$wt"
