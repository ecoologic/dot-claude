---
description: Marks this session for claude evaluation
disable-model-invocation: true
allowed-tools: Bash(~/.claude/commands/scripts/improve-flag.sh *)
model: haiku
---

# Improve flag

!`~/.claude/commands/scripts/improve-flag.sh ${CLAUDE_SESSION_ID}`

1. Print the line above verbatim, nothing else. The script already flagged the session; extra text hides it
1. Don't call a tool. The work is done before this turn starts
