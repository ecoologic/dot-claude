---
description: Explain the options of the most recent decision in this conversation (pros and cons, with a recommendation), then re-ask on `ask`
argument-hint: "[ask | <channel or focus>]"
disable-model-invocation: true
---

# Pros and cons

The `AskUserQuestion` preview pane truncates with `N lines hidden`, with no scroll. Chat has no such limit.

| Command argument, or next user message | Mode |
|---|---|
| empty, or a focus (eg `web`, `git`) | Explain |
| `ask` (also as a plain next message, after Explain) | Ask |

## Source

The most recent of these in the conversation holds the options:

1. An `AskUserQuestion` call
1. An assistant message that lists alternatives (eg a `/m` list of better implementations)
1. A user message that poses alternatives (eg "A or B?")

1. Keep the source order and wording. Only re-letter them `A`, `B`, `C`
1. A source lists alternatives to a current design → the current design is an option too
1. Several decisions in the source → explain each, numbered `D1`, `D2`
1. Unsure which message is the source → take the most recent. Print it as a `❗❗ASSUMPTION❗❗` line
1. Fewer than 2 options found → say so in one line, then stop. NEVER invent options

## Explain

1. Read `~/.claude/skills/ask-user-question/references/pros-cons.md`. Run its Research and Print sections
1. A focus given as the command argument → search that channel first

## Ask

1. Follow the Ask section of `~/.claude/skills/ask-user-question/SKILL.md`
1. Source is an `AskUserQuestion` call → use the SAME question, header, labels, order and `multiSelect`
1. Else → build the call from the Print: its title, labels and order. `header` max 12 chars
1. Print nothing else in chat. The dialog covers it
