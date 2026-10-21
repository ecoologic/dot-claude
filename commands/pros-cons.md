---
description: Explain the options of the last AskUserQuestion in chat (pros and cons, with a recommendation), then re-ask on `ask`
argument-hint: "[ask | <channel or focus>]"
disable-model-invocation: true
---

# Pros and cons

The `AskUserQuestion` preview pane truncates with `N lines hidden`, with no scroll. Chat has no such limit.

| Command argument, or next user message | Mode |
|---|---|
| empty, or a focus (eg `web`, `git`) | Explain |
| `ask` (also as a plain next message, after Explain) | Ask |

1. No `AskUserQuestion` call exists in this conversation → say so in one line, then stop. NEVER invent options

## Explain

1. Read `~/.claude/skills/ask-user-question/references/pros-cons.md`. Run its Research and Print sections
1. A focus given as the command argument → search that channel first

## Ask

1. Follow the Ask section of `~/.claude/skills/ask-user-question/SKILL.md`
1. Use the SAME question, header, labels, order and `multiSelect` as the rejected call
1. Print nothing else in chat. The dialog covers it
