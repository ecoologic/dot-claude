---
description: Tick epic-progress.md from the doc headers, then print the next a-command to run
argument-hint: "[<epic-slug>]"
allowed-tools: [Read, Glob, Grep, Write, Edit, Bash(git rev-parse:*), Bash(date:*), Bash(git symbolic-ref:*), Bash(git branch:*)]
disable-model-invocation: true
context: fork
model: sonnet
effort: low
background: false
---

# Check the epic progress

Tick `epic-progress.md` from the doc headers on disk, then print the next command. Never run a stage. `/a-epic` owns the epic and its story list; this command never creates them.

Every `a-*` command that writes a doc header runs this file in a subagent as its last step. The user also runs it by hand. Both run in an isolated context without chat history: read every input from disk. Every run is idempotent: it rebuilds each row from the headers, so a run fixes what an earlier or a parallel run missed.

## Core rules

1. `epic-progress.md` is the state. Read it first, then seed or extend it, editing it row by row, section by section — NEVER rewrite the whole file, except the one-time legacy migration, per the template's `## Legacy matrix`
1. `a-check` is the only writer of `epic-progress.md`. A caller writes it only by following this file
1. An `Edit` fails because the file changed since its read → a parallel run wrote it. Read it again, then redo Step 2. NEVER overwrite it with `Write`
1. Every write to `epic-progress.md` refreshes its own `updated` header, per conventions `## Document header`
1. Tick a row only when Step 2 sets a Status that ticks it, per the Done rule in the template's `## Columns`, or when seeding the `a-epic` row per its `## Legacy matrix`. NEVER a hash, a SHA, or any other manufactured evidence
1. A doc's `status: approved` means the user approved the doc, per conventions `## Document header` — NEVER that its code exists or its criteria pass. Only a ticked `a-implement` or `a-finish` row records delivery. NEVER report an `approved` story or design as delivered
1. A legacy `a-check <n-m>` row is the retired code-review stage, history only. It is not this command. NEVER gate on it, NEVER print it as the next command

## Step 0: Resolve the epic

1. Read `~/.claude/commands/a-templates/conventions.md`. Resolve the epic slug per conventions `## Selector resolution`'s "every other `a-*` command" row. Run from the main repo or a worktree, per `## Where a command runs`
1. `$ARGUMENTS` = `[<epic-slug>]`. A caller passes its own epic slug
1. No slug resolves → stop. Report the candidate slugs and `/a-check <epic-slug>`. NEVER guess, NEVER create `$EPIC_DIR`. Why: this isolated context cannot ask the user
1. `$EPIC_DIR/epic.md` is missing → stop. `/a-epic` has not produced its output yet

## Step 1: Seed or extend `epic-progress.md`

Read `~/.claude/commands/a-templates/epic-progress.md` and follow its `## Row shape`, `## Mutability`, and `## Legacy matrix` exactly.

1. `$EPIC_DIR/epic-progress.md` is missing → create it from the template, seeded per `## Row shape`
1. It exists and is legacy, per the template's `## Legacy matrix` → migrate it into the new shape on this write, once
1. It exists and is current shape → read it whole, then apply every `## Row shape` and `## Mutability` rule that now applies

## Step 2: Reconcile against disk

1. Every row's Artefact is a doc (`epic.md`, `epic-architecture.md`, `story-N.md` for the `a-story` and `a-finish` rows, `story-N-design.md`, `story-N-plan-ac-M.md` for the `a-plan` and `a-implement` rows, a legacy `a-check` row and a legacy `a-plan <n-m>` row, every `story-N-plan-ac-*.md` for an `a-plan <n>` row of the earlier shape) → read every header with ONE Grep tool call: path `$EPIC_DIR`, glob `*.md`, pattern `^((updated|status|criteria|branch|pr):|# |### Criterion )`, output mode `content`, with line numbers. Each line carries its file name
1. Take each file's first match per key, within its first 7 lines. A later key match is body text. Exception: the `### Criterion <m>` lines of `story-N.md` list the story's criteria, wherever they sit
1. Resolve each criterion to its plan per conventions `### Plan lookup`, from the `criteria` matches
1. A file whose only match is its `#` title has no header. A file with no match is missing from disk
1. NEVER Read an artefact here, NEVER run Bash `head` or `grep`, NEVER `shasum`
1. The header's `updated` matches the row's Updated cell → the row is current, leave Status and Updated alone
1. It differs, or the row has no Updated yet → copy `status` and `updated` from the header into the row
1. No header at all → the artefact is legacy: Status becomes `legacy`, Updated `-`. Keep any tick the row already had; NEVER newly tick a legacy row
1. The artefact is missing from disk → leave the row `[ ]`, Status and Updated unchanged
1. Branch comes from a header, once it sets one: an `a-implement` row, or a legacy `a-check` row, copies its plan's `branch`; every other row keeps `-`
1. Tick a row `[x]` only when its refreshed Status ticks it, per the Done rule in the template's `## Columns`. NEVER downgrade or remove a tick already present
1. A row refreshed or newly ticked here triggers its `## Row shape` appends. Append those rows, then reconcile them too
1. Repeat against that same Grep output until a pass changes nothing further. NEVER grep again in this step

## Step 3: Find the next stage

1. Read the completion matrix top to bottom, skipping legacy `a-check` rows. The first row with `[ ]` is the next stage
1. That row is `a-epic` → read `epic.md`'s header: `status: draft` → the next command is `/a-epic <slug>`; headerless (legacy) → the next command is `/a-edit epic <details: add the document header>`. Write `## Blocked` in `epic-progress.md`: the `a-epic` row, the exact reason, and that command. Leave every tick alone. Go to Step 4
1. Every row ticked, legacy `a-check` rows aside, and `## Story Order` has no story left without rows → the epic is complete
1. Every row ticked, legacy `a-check` rows aside, but a story remains in `## Story Order` → append that story's `a-story` row per the template's `## Row shape`, and take it as the next stage
1. Any case but the `a-epic` one → empty `## Blocked` if it holds an earlier gate. Go to Step 4

## Step 4: Append findings

Append one line per finding this run produced to `epic-progress.md`'s `## Findings`, newest last, per the template's `## Shape`: any drift Step 2 found, a legacy migration Step 1 performed, any row refreshed, and any other anomaly this run hit. Nothing new this run → leave `## Findings` unchanged.

## Step 5: Report the next command

Print the exact command to type next, from the first unticked row of Step 3, then stop. Render its Stage cell as a slash command: prefix `/`, and a hyphenated number pair (story-criterion) becomes two space-separated numbers — `a-implement 3-1` renders as `/a-implement 3 1`. A legacy `a-plan <n-m>` row renders as `/a-edit plan <n> <m>` when its plan exists, else `/a-plan <n>`.

| Next unticked row | Print |
| --- | --- |
| `a-epic` (always a gate, per Step 3) | `/a-epic <slug>` when `epic.md` is `draft`, or `/a-edit epic <details: add the document header>` when it is legacy |
| `a-story <n>` | `/clear`, `/a-story <n>`, with `<n>` read from the row's Stage cell, never `<previous> + 1` |
| `a-design <n>` | `/a-design <n>` |
| `a-plan <n>` | `/clear`, then `/a-plan <n>` from the main repo root |
| `a-implement <n-m>` whose criterion has no plan, per conventions `### Plan lookup`. This row wins over the `a-implement` row below | the print of the `a-plan <n>` row above |
| `a-implement <n-m>` | every ready criterion's `/a-implement <n> <m>`, per conventions `## Criterion branches`, one session each |
| `a-finish <n>` | `/clear`, then `/a-finish <n>` from the main repo root |
| none — every row ticked and `## Story Order` is exhausted | nothing to run; report the epic complete |

## Important notes

1. NEVER infer the next story by incrementing the last one; per conventions `## Story numbers`, `## Story Order` is the only sequence
1. NEVER edit any doc but `epic-progress.md`
1. Per conventions `## Git`: the user commits `$PLANNING_ROOT` by hand; `a-check` never commits

## Report

1. Delivery per story: the story's ticked `a-implement` rows by criterion, or `no code yet` when none is ticked
1. Any row refreshed or ticked this run, and the artefact behind it
1. The gate, or `complete`
1. The path of `epic-progress.md`
1. The exact next command to type, per Step 5

## Error Handling

When stopping due to a missing, unreadable, or malformed input:
1. Print the exact absolute path that was checked
2. Print which step of this command failed (step number and name)
