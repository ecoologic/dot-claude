# Pros and cons

Read this file for each important decision, from the `ask-user-question` skill or the `/pros-cons` command.

1. The options come from the decision at hand. Under `/pros-cons`, they come from the most recent `AskUserQuestion` call: keep its labels and order
1. ALWAYS recommend one option. Why: the user wants a default to accept or veto

## Research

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
1. Judge the findings YOURSELF. Pick the option with the fewest `always` cons. State the trade-off you accept

## Print

Print in chat, never in `preview`. ALWAYS end with the line `Reply with your choices (eg "D1 A"), or say "ask".` and END the turn.

```md
---
# D<n>: <short title>

50 words max describing the issue

15 words max on WHY it is a problem

Recommendation: Option <X>. <20 words max: why, and the trade-off accepted>

## Option A ✅

Example: <ELI5, 20 words max: the option working>

Pros
1. <15 words max>

Cons
1. <15 words max> (always | edge case | theoretical)
```

1. One `## Option` section per option, lettered `A`, `B`, `C`
1. `✅` marks the recommended option in its heading, and only that one
1. The example shows the option working. It does not describe it
1. Word caps are hard limits
