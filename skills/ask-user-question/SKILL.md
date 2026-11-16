---
name: ask-user-question
description: MUST use as soon as a decision or a list of proposals appears, before any `AskUserQuestion` call, when choosing between options, offering the user a choice, asking which approach to take, or reviewing critic or plan proposals. Investigates first, decides and logs low-level details without asking, and asks only the important decisions with `AskUserQuestion` and a recommended option.
---

# How to decide or ask

1. Triage every decision first. Why: questions about low-level details bury the decisions that matter
1. A trigger of this skill NEVER forces a question. To decide and log is a valid outcome. Why: a skill that always asks is pointless
1. Need a full explanation? The user dismisses the dialog and runs `/pros-cons`. Why: the explanation costs tokens only when the user wants it
1. The user answers `explain` (Other field) → invoke the `explain` skill. Why: it gives a plain-language explanation, then re-asks

## Triage

1. Investigate BEFORE you classify. Run your own lookups: `Read`, `Grep`, memory, `git log`, tool schemas. NEVER spawn a subagent for this. Why: most "unknowns" sit in the code, docs or memory
1. Live state (a feature flag, an API, a deploy, a CI run) → read it yourself with a read-only MCP, API or CLI call. Why: a read changes nothing, so it needs no permission
1. NEVER offer "check for me", "investigate" or "verify" as an option. Run the check, then ask with the result. Why: the user wants answers, not a request to look
1. Classify each candidate with the table:

| Kind | Signs | Action |
|---|---|---|
| Discoverable | a lookup answers it: code, docs, memory, a skill, a tool schema, a convention, a read-only query of a live system | Apply it. Log it with the source |
| Low-level | reversible in one edit, no effect outside the task, the user would accept your default | Decide. Log it with the why |
| In-task fix | a reversible defect that blocks or breaks the asked goal, in code you touch | Fix it. Log it with the why. Why: a correct result is part of the task, not a scope change |
| Important | a user choice: taste, priority, budget, scope (new deliverables), or permission for a hard-to-reverse or outward-facing action | Ask |
| Important | a true unknown: no channel you can reach answers it, read-only tools included | Ask |

1. Answer changes nothing you do next → drop it. Why: a question with no effect wastes the user's attention
1. Unsure and reversible → low-level. Why: the log lets the user veto. More questions cut autonomy
1. Unsure and hard to reverse → important
1. Size each important candidate by its impact on the final solution, not on effort: `XS`, `S`, `M`, `L`, `XL`. Under `M` → apply the best option as low-level. Why: a small impact does not earn the user's attention
    1. `XS`: no visible change in the final solution. `M`: changes one part of it. `XL`: changes all of it
1. Hard-to-reverse, destructive or outward-facing → ALWAYS important, even with an obvious default. Why: only the user approves the final payload or action. A correction is not that approval: show the corrected payload and ask again. This rule beats the low-level row
1. A calling command prescribes one Accept/Reject question per item → still triage. Ask only the important items

## Log

Print one table for discoverable, low-level and in-task fix decisions, before any question:

| # | Decision | Why or source |
|---|---|---|

1. The user reverses a row by its number. NEVER ask for approval of a logged row

## Ask

Call `AskUserQuestion` for the important decisions. Its defaults apply, plus:

1. Put the recommended option first. Add `(Recommended)` at the end of its label. Why: the user wants a clear default to accept or veto
1. Each option `description` names its main trade-off. Why: the dialog then shows a compact pros and cons, with no extra turn
1. Put the impact size in the `question`, eg `(impact: L)`. Why: the user sees how much the answer matters
