---
name: ask-user-question
description: MUST use as soon as a decision or a list of proposals appears, before any `AskUserQuestion` call, when choosing between options, offering the user a choice, asking which approach to take, or reviewing critic or plan proposals. Decides low-level details without asking and logs them. Explains the pros and cons of important decisions in chat, with a recommendation, before asking.
---

# How to decide or ask

1. Triage every decision first. Why: questions about low-level details bury the decisions that matter
1. ALWAYS recommend one option for every decision. Why: the user wants a clear default to accept or veto
1. NEVER explain and open the `AskUserQuestion` dialog in the same turn. Why: the dialog covers chat text

## Triage

| Kind | Signs | Action |
|---|---|---|
| Discoverable | code, docs, memory, a skill or a tool schema gives the answer | Apply it. Log it with the source |
| Low-level | reversible in one edit, no effect outside the task, a convention settles it | Decide. Log it with the why |
| Important | hard to reverse, outward-facing, public API or data, cost, security, scope change, a priority only the user knows | Explain, then ask |

1. Unsure and reversible → low-level. Why: the log lets the user veto. More questions cut autonomy
1. Unsure and hard to reverse → important
1. A calling command prescribes one Accept/Reject question per item → still triage. Ask only the important items

## Log

Print one table for discoverable and low-level decisions, before any explanation:

| # | Decision | Why or source |
|---|---|---|

1. The user reverses a row by its number. NEVER ask for approval of a logged row

## Explain

1. Read `references/pros-cons.md`. Run its Research and Print sections for each important decision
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
