---
name: cp
description: Copies one line for the current session to the macOS clipboard and prints it - plan (code command for the plan file), wt (this session's /wt worktree path), gh (its PR URL), br (its branch). User-only, run as /cp.
argument-hint: <plan|wt|gh|br>
disable-model-invocation: true
allowed-tools: Bash(${CLAUDE_SKILL_DIR}/scripts/cp.sh *)
model: haiku
---

# Copy

!`${CLAUDE_SKILL_DIR}/scripts/cp.sh ${CLAUDE_SESSION_ID} $ARGUMENTS`

1. ALWAYS print the line above verbatim, nothing else. The script already copied it; extra text hides it
1. NEVER call a tool. The work is done before this turn starts
