---
description: Plan the next chunk of acceptance criteria of one story, sized from the design, then verify it critically
argument-hint: "[<story-number>] [details]"
allowed-tools: [Read, Glob, Grep, Write, Edit, Bash(git rev-parse:*), Bash(date:*), Bash(git symbolic-ref:*), Bash(git branch:*), Bash(git -C:*), Bash(gh pr list:*), Agent, AskUserQuestion, Skill]
disable-model-invocation: true
---

# Story Plan

### Pipeline I/O

| Direction | File | Description |
| --------- | ---- | ----------- |
| **In** | `~/.claude/commands/a-templates/conventions.md` | Shared path resolution, selector resolution, and repo conventions |
| **In** | `~/.claude/commands/a-templates/story-ac.md` | The template for every output document |
| **In** | `~/.claude/commands/a-templates/plan-procedure.md` | The per-chunk procedure. Passed to the planning subagent; the main session never follows it |
| **In** | `$EPIC_DIR/story-<story-number>.md` | The criteria verbatim, the story's assumption ledger, and its `## Findings` |
| **In** | `$EPIC_DIR/story-<story-number>-design.md` | The agreed design: contracts, file structure, components, reuse, migrations, test lines |
| **In** | `$EPIC_DIR/epic.md` | Touched repos and story dependencies |
| **In** | `$EPIC_DIR/story-<story-number>-plan-ac-*.md` | The plans already on disk: resumed when `draft`, the earlier chunks otherwise |
| **In** | `<repo>/README.md`, `<repo>/CLAUDE.md` (root and package level), `<repo>/CONTRIBUTING.md`, `<repo>/CONTEXT.md`, `package.json`, `Makefile`, CI files, per touched repo | Repo conventions, naming baseline, and the verification commands |
| **In/Out** | `$EPIC_DIR/story-<story-number>.md` | Append to `## Findings` only. NEVER change any other section |
| **Out** | `$EPIC_DIR/story-<story-number>-plan-ac-<criteria>.md`, one per run | The implementation plan of the next chunk, with its `criteria` and criterion branch in the header, per conventions `## Chunks` |

## Skills

Read the repo and package skills the design's `> Skills:` line lists, per conventions `## Skills`. A skill about coding, APIs, testing, or the project's own stack applies to the procedure step it covers. Embed its real text in each subagent prompt that needs it.

## Purpose

Turn the NEXT chunk of ONE story into an implementation plan a reader can execute without this conversation, then verify it against the earlier chunks. The user runs this command again for each later chunk. This command should:
- size the criteria with no plan, and pick the next chunk, per conventions `## Chunks`
- plan the chunk in one subagent, per `plan-procedure.md`
- stack the chunk on the last unmerged chunk, per conventions `## Chunks`
- run one critic over the new plan and the earlier ones: size, overlaps, dependencies, and a better design, code reuse included, per `## Critic checks`
- route every design improvement through `/a-edit design`, never apply it here
- settle every assumption the plans coin, and cite by ID the rows they inherit
- record any incongruity against `epic.md`, `epic-architecture.md`, or a repo's `CONTEXT.md` as a finding

## Rules

- Plan ONE chunk of ONE story per run
- NEVER plan a chunk while an earlier plan of the story has a `status` that does not start with `implemented`. Why: the new plan reads the earlier chunks' committed code
- NEVER broaden scope into unrelated cleanup, opportunistic refactors, or another story
- NEVER change the design here. A design gap or a design improvement is a gate, see Step 4
- NEVER invent a contract, a name, a signature or a route the design does not carry
- NEVER phase a plan by layer, per conventions `## Vertical slicing`
- NEVER write application code, and NEVER create commits. `/a-implement` owns both
- NEVER write files outside `$EPIC_DIR`
- NEVER write `epic.md`, `epic-architecture.md`, or a repo's `CONTEXT.md`; append the finding to `story-<story-number>.md`'s `## Findings` instead, per conventions `## Findings`
- NEVER edit any section of `story-<story-number>.md` except `## Findings`, and NEVER edit `story-<story-number>-design.md` at all
- NEVER apply a finding yourself; `/a-finish` applies them
- Only the main session asks the user, writes `story-<story-number>.md`, and assigns assumption IDs. A subagent does none of the three
- NEVER start the implementation, and NEVER offer to; the user runs `/a-implement` when the plan is right
- Prefer existing code patterns, file placement conventions and interfaces over inventing new ones
- Express the plans in the documents, not in chat

## Step 1: Resolve required inputs

1. Read `~/.claude/commands/a-templates/conventions.md`. Follow its selector resolution.
1. `$ARGUMENTS` = `[<story-number>] [details]`. The first integer is the story number; the rest is high-priority guidance for this run, passed to every subagent.
1. No story number in `$ARGUMENTS` → resolve it per conventions `## Selector resolution`. Its ask lists the story numbers that have a `story-N-design.md` on disk.
1. Memory records `Criterion: none`, per conventions `## Memory`.

Read (stop if any are missing):
- `$EPIC_DIR/story-<story-number>.md`
- `$EPIC_DIR/story-<story-number>-design.md`
- `$EPIC_DIR/epic.md`
- `~/.claude/commands/a-templates/story-ac.md`
- every `$EPIC_DIR/story-<story-number>-plan-ac-*.md` already on disk

Follow all references from planning artifacts. Stop and report any unreadable reference.

Check `story-<story-number>-design.md`'s ledger per conventions `### Entry gate`, with `/a-edit design <story-number>`.

Map every criterion in `story-<story-number>.md`'s `## Acceptance Criteria` to its plan, per conventions `### Plan lookup`. Then take the first row that matches:

| Plans on disk | Action |
| --- | --- |
| A plan is `draft` | Resume it in Step 2. Skip Step 1b |
| A plan is `approved` | Report it, name `/a-implement <story-number> <lead>`, and stop |
| Every criterion has a plan | Report each plan's `status`, name `/a-edit plan <story-number> <criterion-number> <guidance>` for a revision, or `/a-finish <story-number>`, and stop |
| Otherwise | Size and pick the next chunk in Step 1b |

Find the code source, once per touched repo: the plan with the highest lead whose `branch` is not merged, per conventions `## Criterion branches`. Run its `gh pr list` with `--repo <owner>/<repo>`, taken from `git -C <dev-root>/<repo> remote get-url origin`. Why: this command can run outside the repo. Its worktree, per conventions `### Criterion worktree lookup`, is the code source. No such plan → `<dev-root>/<repo>`. No worktree for that plan → STOP, and report its branch.

Output:
```text
Story: <story-number> — <title>
Epic dir: <EPIC_DIR>
Repos: <repo>, <repo>
Design: loaded
Criteria: <count>; planned: <list or none>; with no plan: <list>; to resume: <lead or none>
Code source: <path per repo>
```

## Step 1b: Size and pick the chunk

Send ONE `Agent`, `model: sonnet`: the sizer. It gets the criteria with no plan, the absolute paths of `conventions.md`, `story-<story-number>.md` and `story-<story-number>-design.md`, and the code source. It edits nothing. Per criterion, it returns the files it touches, from the design's `## File Structure` and `## Contracts`, and its LOC, per conventions `## Chunks`.

Pick the chunk:
1. The criteria with no plan total at most 1000 LOC → they are the chunk. Its lead is the lowest
1. Else the seed is the lowest criterion with no plan. It is the lead
1. Walk the other criteria with no plan in criterion order. Add each one that shares a file or a contract with the chunk and keeps the total at most 1000 LOC. Skip the others, and keep walking
1. The seed alone is over 1000 LOC → a chunk of one. Append a finding to `story-<story-number>.md`'s `## Findings`: split that criterion

Print the sizer table, then the pick, then END the turn:

| Criterion | Files | LOC | Shares with |
| --- | --- | --- | --- |

```text
Chunk: <criteria>; LOC: <total>; branch: <branch>
```

The user accepts, changes the members, or picks in the dialog, per the `ask-user-question` skill. The lead NEVER changes.

## Step 2: Plan the chunk

Send ONE `Agent`, `model: sonnet`. Its prompt carries only:
1. the chunk's criteria and its lead, and whether it plans or resumes
2. the absolute paths of `conventions.md`, `plan-procedure.md`, `story-ac.md`, `story-<story-number>.md`, `story-<story-number>-design.md`, and `epic.md`. NEVER pass this file
3. the touched repos, as `<dev-root>/<repo>` paths, and the code source per repo
4. the real text of every repo skill that matches, per conventions `## Skills`
5. this run's guidance
6. the instruction: read `plan-procedure.md` and follow it exactly

NEVER restate the procedure in the prompt. The subagent reads it, per conventions `## Single source of facts`.

Wait for the subagent. Collect its return, per `plan-procedure.md`'s `### Return`.

## Step 3: Verify the plan

Send ONE fresh `Agent`, `model: opus`: the critic. It gets the absolute paths of `story-<story-number>.md`, `story-<story-number>-design.md`, every `story-<story-number>-plan-ac-*.md`, the new plan's lead, and the code source per repo, plus the matching repo skill text. It gets none of the planner's or the sizer's returns or reasoning.

It follows `## Critic checks`, and returns proposals only. It edits nothing.

## Step 4: Resolve with the user

Triage every critic proposal, then every design gap and open question the planner returned, per the `ask-user-question` skill:
1. A plan fix that a repo convention, a skill or the design settles, or that one edit reverses → accept it without a question. Log it in the skill's table
1. A design change, a design gap, a story change, or an open question → important. Ask per the skill
1. The user vetoes a logged row by its number → treat it as rejected

Route each accepted item:

| Kind | Route |
| --- | --- |
| Plan fix | Re-run the planner, per Step 2, with the accepted change as guidance. A criterion dropped from the chunk goes back to the criteria with no plan |
| Design change, or design gap | Record it; the run stops at Step 5 |
| Story change: a cycle, or criteria to split or merge | Append a finding to `story-<story-number>.md`'s `## Findings`, targeting `story-<story-number>.md`; the run stops at Step 5 |
| Rejected | Nothing. Report it in Step 6 |

After any plan fix, run Step 3 again. Stop the loop when a critic round returns no proposal the user accepts.

## Step 5: Settle the ledger and the findings

Per conventions `## Assumptions`:
1. Number every new row the planner returned, one at a time, as `A-STORY-<story-number>-<n>`. Continue the highest number in `story-<story-number>.md`, `story-<story-number>-design.md` and every `story-<story-number>-plan-ac-*.md`. NEVER renumber a row
1. Edit each row into the new plan's `## Assumptions`
1. Settle every row per conventions `### Settle`. The planner already marked what the code settles. Its gate protects `/a-implement`

Append every finding the planner returned to `story-<story-number>.md`'s `## Findings`, per conventions `## Findings`, a story-order conflict included.

A design change or a story change recorded in Step 4 → STOP now. The plan stays `draft`. Hand off one `/a-edit story <story-number>` or `/a-edit design <story-number>` line per recorded change, per conventions `## Edit handoff`, with that change as guidance. The stage to rerun is `/a-plan <story-number>`, which resumes the `draft` plan

## Step 6: Present to user

Summarize the new plan:

| Chunk | Plan | Parents | LOC | Files (create / edit) | Steps (independent) | Verification rows | `browser` row |
| --- | --- | --- | --- | --- | --- | --- | --- |

Then:
1. the criteria still with no plan, for the next `/a-plan <story-number>` run
1. the critic proposals accepted, and the ones rejected
1. the assumption ledger: rows verified from code, rows the user resolved, rows invalidated
1. findings appended to `story-<story-number>.md`
1. verification checks with no command found, as risks
1. anything the design left `TODO` that a criterion needs

Present the plan for one round of revision. Set `status: approved` when the user approves it, per conventions `## Document header`. Then go to Step 7. Its report names the next command. NEVER start the implementation, and NEVER offer to.

## Critic checks

The critic reads the design, every plan of the story, and the code source around the planned files. The new plan is the one it judges; an earlier plan is context only. The list is open: any other overlap, or any better design, is a proposal too.

| # | Check | Kind of proposal |
| --- | --- | --- |
| 1 | Two plans build the same code | Design change: one extraction, owned by one chunk |
| 2 | A plan builds code the repo already has | Design change: reuse it |
| 3 | Two plans own the same file | Plan fix: one owner; the other plan names it as a parent |
| 4 | One contract, two shapes across plans | Design change: one contract |
| 5 | A plan consumes what another plan produces, with no `AC <criterion-number>` line for it. A chunk below the parent in the stack counts as present | Plan fix: add the parent, a later criterion included |
| 6 | The parents form a cycle | Story change: split or merge the criteria |
| 7 | Two `### Outcome` sections overlap in behaviour | Plan fix: one owner |
| 8 | A simpler contract, fewer layers, or fewer files would deliver the same criteria | Design change |
| 9 | Duplicated test lines across plans | Plan fix: one owner |
| 10 | A plan misses a `browser` row its _Then_ needs | Plan fix |
| 11 | The chunk is likely over 1000 LOC, or a member shares no file or contract with the others, per conventions `## Chunks`. Exempt: a chunk of one, and a chunk that holds every criterion of a story of at most 1000 LOC | Plan fix: drop a member other than the lead |

Each proposal returns: the check number, the affected criteria, the problem, the proposed change, and its kind. At most 60 words each, per conventions `## Size caps`.

## Step 7: Update the epic progress

Run this step last, whenever this run wrote a doc header.

1. Dispatch ONE `Agent`, `model: "sonnet"`, with this prompt, the slug filled in: "Read `~/.claude/commands/a-check.md` and follow it literally, with `<epic-slug>` as its `$ARGUMENTS`. Return only its `## Report`." Why: its reads stay out of this session's context
1. Print its report after this command's own

Then stop.

## Success Criteria

- [ ] exactly one chunk was planned or resumed, and only when every earlier plan's `status` started with `implemented`
- [ ] the chunk follows conventions `## Chunks`: the lead is the lowest criterion with no plan, and the user saw the sizer table before planning
- [ ] the plan's `criteria` and `branch` headers follow conventions `## Chunks` and `## Criterion branches`, and froze at `approved`
- [ ] the plan names its parent as an `AC <criterion-number>` line: the last unmerged chunk, or none
- [ ] the plan was written by its subagent; no prompt restated `plan-procedure.md`
- [ ] the critic ran after every planning round, with none of the planner's or the sizer's reasoning
- [ ] every design change went to `/a-edit design`; `story-<story-number>-design.md` did not change
- [ ] every contract in `## Contracts` is copied verbatim from the design; no name, signature or route was invented
- [ ] every verification row names its source file; a criterion whose _Then_ shows in a browser has a `browser` row
- [ ] every new assumption row got its ID from the main session, in sequence; none is left `open` or `cascaded` in an `approved` plan
- [ ] any incongruity against `epic.md`, `epic-architecture.md`, or a repo's `CONTEXT.md` was appended to `story-<story-number>.md`'s `## Findings`, never applied directly
- [ ] no section of `story-<story-number>.md` other than `## Findings` changed
- [ ] the user was asked to review, and no offer to proceed to `/a-implement` was made

## Error Handling

When stopping due to a missing, unreadable, or malformed input:
1. Print the exact absolute path that was checked
2. Print which step of this command failed (step number and name)

- **`story-<story-number>-design.md` missing** — name `/a-design <story-number>` as the command that must run first, and stop
- **An assumption row in `story-<story-number>-design.md` is still `open` or `cascaded`** — print the row, and hand off `/a-edit design <story-number>` per conventions `## Edit handoff`. NEVER settle it here
- **The design does not carry a contract a criterion needs** — report exactly what is missing, and hand off `/a-edit design <story-number>` per conventions `## Edit handoff`. NEVER invent it
- **A subagent fails or returns no plan** — report the chunk, and name `/a-plan <story-number>` to resume it
