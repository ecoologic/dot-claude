---
name: plan-copy
description: Copies the plan file path of the current session to the macOS clipboard and prints it. User-only, run as /plan-copy.
disable-model-invocation: true
allowed-tools: Bash(${CLAUDE_SKILL_DIR}/scripts/plan-path.sh *)
model: haiku
---

# Plan copy

!`${CLAUDE_SKILL_DIR}/scripts/plan-path.sh ${CLAUDE_SESSION_ID}`

1. ALWAYS print the line above verbatim, nothing else. The script already copied the path; extra text hides it
1. NEVER call a tool. The work is done before this turn starts
