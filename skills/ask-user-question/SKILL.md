---
name: ask-user-question
description: MUST use as soon as a decision or a list of proposals appears, before any `AskUserQuestion` call, when choosing between options, offering the user a choice, asking which approach to take, or reviewing critic or plan proposals. Decides low-level details without asking and logs them. Explains the pros and cons of important decisions in chat, with a recommendation, before asking.
---

# How to decide or ask

1. Triage every decision first. Why: questions about low-level details bury the decisions that matter
1. ALWAYS recommend one option for every decision. Why: the user wants a clear default to accept or veto
1. NEVER explain and open the `AskUserQuestion` dialog in the same turn. Why: the dialog covers chat text
1. A trigger of this skill NEVER forces a question. To decide and log is a valid outcome. Why: a skill that always asks is pointless

## Triage

1. Investigate BEFORE you classify. Run your own lookups: `Read`, `Grep`, memory, `git log`, tool schemas. Why: most "unknowns" sit in the code, docs or memory
1. Live state (a feature flag, an API, a deploy, a CI run) → read it yourself with a read-only MCP, API or CLI call. Why: a read changes nothing, so it needs no permission
1. NEVER offer "check for me", "investigate" or "verify" as an option. Run the check, then ask with the result. Why: the user wants answers, not a request to look
1. NEVER spawn a subagent per candidate here. Why: the `Agent` research in `references/pros-cons.md` is for important items only
1. Classify each candidate with the table:

| Kind | Signs | Action |
|---|---|---|
| Discoverable | a lookup answers it: code, docs, memory, a skill, a tool schema, a convention, a read-only query of a live system | Apply it. Log it with the source |
| Low-level | reversible in one edit, no effect outside the task, the user would accept your default | Decide. Log it with the why |
| In-task fix | a reversible defect that blocks or breaks the asked goal, in code you touch | Fix it. Log it with the why. Why: a correct result is part of the task, not a scope change |
| Important | a user choice: taste, priority, budget, scope (new deliverables), or permission for a hard-to-reverse or outward-facing action | Explain, then ask |
| Important | a true unknown: no channel you can reach answers it, read-only tools included | Explain, then ask |

1. Answer changes nothing you do next → drop it. Why: a question with no effect wastes the user's attention
1. Unsure and reversible → low-level. Why: the log lets the user veto. More questions cut autonomy
1. Unsure and hard to reverse → important
1. Size each important candidate by its impact on the final solution, not on effort: `XS`, `S`, `M`, `L`, `XL`. Under `M` → apply the best option as low-level. Why: a small impact does not earn the user's attention
    1. `XS`: no visible change in the final solution. `M`: changes one part of it. `XL`: changes all of it
1. Hard-to-reverse, destructive or outward-facing → ALWAYS important, even with an obvious default. Why: only the user approves the final payload or action. A correction is not that approval: show the corrected payload and ask again. This rule beats the low-level row
1. A calling command prescribes one Accept/Reject question per item → still triage. Ask only the important items

## Log

Print one table for discoverable, low-level and in-task fix decisions, before any explanation:

| # | Decision | Why or source |
|---|---|---|

1. The user reverses a row by its number. NEVER ask for approval of a logged row

## Explain

1. Read `references/pros-cons.md`. Run its Research and Print sections for each important decision
1. Research settles the decision → move it to the Log with the source. NEVER print it as a `D` block
1. Tag each `D` block title with its kind: `(user choice)` or `(unknown: <channels checked>)`. Why: an item with no valid tag is trivial. Log it instead
1. End each `D` block with the line `Impact on final solution: <size>`. Why: the user sees how much the answer matters
1. Several important decisions → explain all of them in one turn, numbered `D1`, `D2`
1. END the turn after Print. Why: the user reads first, then decides

## Ask

The user replies with choices (eg `D1 A, D2 B`) → apply them, no dialog. The user says `ask` → call `AskUserQuestion`:

1. ONE question per call. NEVER pass more than one. Why: one decision at a time stays reviewable
1. NEVER pass `preview`. Why: the pane truncates with `N lines hidden` and has no scroll
1. `question`: 50 words max
1. Each option `description`: 15 words max, what the option does
1. Put the recommended option first. Add `(Recommended)` at the end of its label
1. Keep the labels and the order of the Print
