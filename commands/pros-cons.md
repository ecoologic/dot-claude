---
description: Explain the options of the most recent decision in this conversation (pros and cons, with a recommendation), then re-ask on `ask`
argument-hint: "[ask | <channel or focus>]"
disable-model-invocation: true
---

# Pros and cons

The user dismissed a question, or wants more detail on a decision. Explain its options in full in chat. The `AskUserQuestion` preview pane truncates with `N lines hidden`, with no scroll. Chat has no such limit.

| Command argument, or next user message | Mode |
|---|---|
| empty, or a focus (eg `web`, `git`) | Explain |
| `ask` (also as a plain next message, after Explain) | Ask |

## Source

The most recent of these in the conversation holds the options:

1. An `AskUserQuestion` call, answered or dismissed
1. An assistant message that lists alternatives (eg a `/m` list of better implementations)
1. A user message that poses alternatives (eg "A or B?")

1. Keep the source order and wording. Only re-letter them `A`, `B`, `C`
1. A source lists alternatives to a current design → the current design is an option too
1. Several decisions in the source → explain each, numbered `D1`, `D2`
1. Unsure which message is the source → take the most recent
1. Fewer than 2 options found → say so in one line, then stop. NEVER invent options
1. ALWAYS recommend one option. Why: the user wants a default to accept or veto

## Research

1. A focus given as the command argument → search that channel first
1. Taste, priority or budget decision → no research. Recommend from the user's stated goals, memory and project rules. Say that in the recommendation
1. Else, FIRST drop each channel whose `Skip it when` fires. THEN work DOWN the rest. STOP at the first channel that settles it

| Channel | How | Open it when | Skip it when |
|---|---|---|---|
| Memory | `~/.claude/projects/*/memory/` | the choice is a standing preference | the subject is new |
| Codebase | `Grep`, `Glob`, `Explore` | the repo already solves something comparable | nothing comparable exists |
| Git history | `git log -S`, `git log --grep`, `git blame` | the thing is in the tree, or once was | it was never in the tree |
| Web | `WebSearch`, `WebFetch` | the answer is public and versioned. ALWAYS name the version checked | the answer is repo-internal |

1. Channels left after your own lookups → call `Agent` with `model: sonnet`. The prompt MUST carry the exact options, the channels to search, and what your channels returned
1. Paste the real `SKILL.md` text of each skill that fits the domain into the prompt, per the global rules
1. Demand this return shape:
    1. Per option: pros and cons, 15 words max each
    1. Per option: ONE concrete example of it working, chosen to separate it from the other options
    1. Per con: how hard it bites: `always`, `edge case` or `theoretical`
1. Judge the findings YOURSELF. The `always`/`edge case`/`theoretical` labels are input to your judgement, not a scoring rule. Decide only after every option is written. State the trade-off you accept

## Print

Print in chat, never in `preview`. ALWAYS end with the line `Reply with your choices (eg "D1 A"), or say "ask".` and END the turn.

```md
---
# D<n>: <short title>

50 words max describing the issue

15 words max on WHY it is a problem

Impact on final solution: <XS | S | M | L | XL>

## Option A

Example: <ELI5, 20 words max: the option working>

Pros
1. <15 words max>

Cons
1. <15 words max> (always | edge case | theoretical)

✅ Recommended: <X>. <20 words max: why, and the trade-off accepted>
```

1. One `## Option` section per option, lettered `A`, `B`, `C`
1. No option heading carries a marker or a recommendation. Why: the decision comes after all options are written
1. The `✅ Recommended:` line is the last line of each decision, after its last option
1. The example shows the option working. It does not describe it
1. Word caps are hard limits

## Ask

1. The user replies with choices (eg `D1 A, D2 B`) → apply them, no dialog
1. The user says `ask` → invoke the `ask-user-question` skill, then call `AskUserQuestion` with the options from the Print. Source is an `AskUserQuestion` call → reuse its question, header, labels, order and `multiSelect`
