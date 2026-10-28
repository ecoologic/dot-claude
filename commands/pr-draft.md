---
description: Push the current branch, then open a draft PR or update the existing one, following the repo template
argument-hint: "[--base <branch>]"
allowed-tools: Bash, Read, Glob, Grep, Agent
model: haiku
effort: xhigh
disable-model-invocation: true
---

# Draft Pull Request

Push the current branch with `/push`. Then open a draft PR (Pull Request), or update the existing one. The body fills `.github/PULL_REQUEST_TEMPLATE.md`.

## Chat budget

1. ALWAYS keep the chat output of the whole run at max 50 words, progress lines included. Why: the user reads only the result
1. NEVER narrate steps between tool calls
1. The last line is the PR URL plus `(created)` or `(updated)`. No PR exists → exactly `not-created`

## Implementation Steps

### 1. Preflight

Run all checks BEFORE anything that writes. Stop at the first failure. Report the exact reason. Shell variables do not survive between `Bash` calls. Write the resolved values literally in every later command, or redefine them in the same call.

1. Resolve the values:

```bash
git rev-parse --show-toplevel
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
DEFAULT_BRANCH="$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name)"
REPO="$(gh repo view --json nameWithOwner -q .nameWithOwner)"
```

2. `BRANCH` is `DEFAULT_BRANCH` → STOP
3. `gh auth status` fails → STOP
4. `.github/PULL_REQUEST_TEMPLATE.md` is missing → STOP
5. `BASE_BRANCH`: the value after `--base` in `$ARGUMENTS`, else `DEFAULT_BRANCH`. `git rev-parse --verify "origin/$BASE_BRANCH"` fails → STOP
6. `BASE_BRANCH` is not `DEFAULT_BRANCH` and `gh pr list --head "$BASE_BRANCH" --state merged --json number` prints a PR → STOP. The branch needs a rebase onto `DEFAULT_BRANCH`
7. `ISSUE_KEY`: the key at the start of `BRANCH`, eg `PROP-5335-foo`, `PROP-5335/foo`, `prop-5335_foo` all give `PROP-5335`. Empty output → the one issue key the user named for this work in the conversation. Else none

```bash
echo "$BRANCH" | grep -oiE '^[A-Z][A-Z0-9]+-[0-9]+([/_-]|$)' | grep -oiE '^[A-Z][A-Z0-9]+-[0-9]+' | tr a-z A-Z
```
8. `gh pr view --json url -q .url` prints a URL → record `PR_URL`, UPDATE mode. Else CREATE mode

### 2. Push

1. `git status --porcelain` is not empty → commit it, per the repo's commit convention. NEVER stash
2. Call the `Agent` tool ONCE, `model: "haiku"`, with this prompt:

```text
Read ~/.claude/commands/push.md and follow it literally in <REPO_ROOT>.
You cannot dispatch the conflict agent of its step 3: on a rebase conflict, run `git rebase --abort` and stop.
Report: its step 6 report, or the failed command and its error.
```

3. Verify. `git rev-parse HEAD` MUST equal `git rev-parse "origin/$BRANCH"`. Else STOP, print the agent's failed command, and tell the user to run `/push`
4. `HEAD` never moves after this step

### 3. Read the diff once

The ONLY step that reads diff content. EVERY `git diff` carries these excludes:

```bash
EXCLUDES=(':(exclude)**/*.lock' ':(exclude)**/pnpm-lock.yaml' ':(exclude)**/*.snap' ':(exclude)**/*.generated.*')
```

1. `git diff --shortstat "origin/$BASE_BRANCH...HEAD" -- . "${EXCLUDES[@]}"`. Insertions plus deletions is `DIFF_TOTAL`
2. `git diff "origin/$BASE_BRANCH...HEAD" -- . "${EXCLUDES[@]}"`

### 4. Write the title and the TLDR

Sources: the branch name, `git log --oneline "origin/$BASE_BRANCH..HEAD"` and the diff. Commit subjects are hints. The diff decides what changed.

1. Title: telegraphic, a few words
    1. Inspired by the branch name
    1. NO Jira key, conventional-commit prefix, story or AC (Acceptance Criteria) numbers
    1. Connected PRs in different repos share one prefix
2. TLDR: 6 numbered items MAX, 100 words MAX. HARD limits
3. Each item: one important change, for the user (feature) or the developer (refactor)
    1. Start with a verb of change: adds, removes, replaces, moves, renames, fixes
    1. A behaviour change states the before and the after
    1. NEVER describe a state, or what stays the same. A reader MUST learn what this PR does
    1. A sub-item explains WHY, only when needed
4. Minor changes: NEVER in the title or the TLDR, unless they are the PR's main focus. They hide the important changes
    1. Examples: logging, error handling, validation, types, refactoring, naming
5. NEVER repeat the title. NEVER name files or symbols
6. The TLDR replaces the empty `-` stub under the description header. No stub → it goes after the description's comments and ticket line

### 5. APIs and Migrations

Subsections after the TLDR, in this order: `### APIs`, `### Migrations`. Every line points at a diff line, else it is not listed.

1. Endpoints: method uppercase. Path as it resolves at runtime, mount prefix included; `grep` for the mount when the diff lacks it
2. Path params in `{braces}`: `:id`, `<int:id>`, `[id]` all become `{id}`
3. `Body:` and query params ONLY when they changed, per the **api** skill's endpoint format
4. Markers: `+` added, `~` contract changed (body, query, response, status, auth), `-` removed. Internals-only changes are NOT listed
5. Public exports: a second fenced block, tagged with the source language, same markers. Only symbols reachable from a public entry point (`package.json` `exports`/`main`/`types`, `src/index.*`, `__init__.py`, `mod.rs`)
6. Migrations: canonical DDL, one `;`-terminated statement per line, forward only. ORM schema edits become the equivalent DDL
7. OMIT an empty block. OMIT an empty subsection. NEVER write `N/A`

````markdown
## Description

1. Adds CSV export of a user's own data to the account page.
2. Replaces the status query param with a filter object.

### APIs

```sh
+ POST /users/{id}/exports Body: { "format": "csv" }
~ GET /users?filter[status]="active"
```

### Migrations

```sql
CREATE TABLE exports (id uuid PRIMARY KEY, user_id uuid NOT NULL);
```
````

### 6. Diagram when large (skip)

We currently have a service for this step; DON'T DRAW ANY UML. Move to the next now.

1. The design section: the template section whose comment asks for diagrams. `LIMIT`: the diff size its comment sets, else 300. `DIFF_TOTAL` of `LIMIT` or less → skip
2. Call the `Agent` tool ONCE, `subagent_type: "uml-diagram"`, mode `pr`. Pass `REPO`, `SHA="$(git rev-parse HEAD)"`, `BRANCH`, `BASE_BRANCH` as `DEFAULT_BRANCH`, the TLDR, and the design section's comment verbatim
3. Paste its `### Changes` section VERBATIM at the end of the design section, else as the last description subsection. Undiagrammable → omit it

### 7. Fill the rest of the template

Steps 4 to 6 write ONLY inside the description and design sections. Elsewhere, fill only what the diff or the branch name answers mechanically. An untouched prose item beats a guess.

1. Obey the template's instruction comments
2. NEVER delete a section, comment, legend or footer
3. `ISSUE_KEY` set and the ticket slot empty → fill it. The slot is the first blank line after a comment that shows a ticket URL, else the empty `-` item under the tickets header. Write `[ISSUE_KEY](URL)`, with the URL of the template example and its key replaced, else the bare `ISSUE_KEY`. NEVER edit the comment itself
4. NEVER touch other tickets, documentation links, screenshots or testing prose. These belong to the author
5. Mark EVERY checklist item, spelt as the template legend shows (eg `[X]`). Relevant: the change needs it, eg a new env var needs `.env.template` and 1Password. Judge relevance from the diff, never from the change type (bug fix, feature)

| Relevant | Done | Mark |
|---|---|---|
| No | — | `[N/A]` |
| Yes | Yes, the diff shows it | `[x]` |
| Yes | No | `[ ]`, plus the reason when the template legend asks for one |

6. A relevant action outside this repo (Postman, 1Password, a Terraform PR): NEVER tick it. Leave `[ ]` with "author to confirm". The diff cannot show it done
7. Tests, as an item or a question: done when the diff changes test files. Not applicable when it touches no executable code. Else not done. A question keeps the template's own answer wording

### 8. Create or update

Write the body to a temporary `BODY_FILE`.

#### CREATE mode

```bash
gh pr create --draft --base "$BASE_BRANCH" --title "$TITLE" --body-file "$BODY_FILE"
```

`BASE_BRANCH` is not `DEFAULT_BRANCH` → link the stack, bottom first, by PR number only (a branch name makes `gh stack link` push):

```bash
gh stack link "$(gh pr view "$BASE_BRANCH" --json number -q .number)" "$(gh pr view --json number -q .number)"
```

`gh extension list` lacks `github/gh-stack` → skip the link. Report `gh extension install github/gh-stack`.

#### UPDATE mode

MERGE into the existing body. NEVER overwrite it.

1. `gh pr view "$PR_URL" --json body -q .body > "$OLD_BODY_FILE"`
2. Replace the description section, down to the next header of its level, with the new one. No description section → add the new one first. A new diagram replaces the old `### Changes` subsection
3. Keep EVERY other section byte for byte. Step 7 fills only unresolved items
4. `gh pr edit "$PR_URL" --body-file "$BODY_FILE"`
5. NEVER pass `--title`, `--draft` or `--ready`
6. Pass `--base "$BASE_BRANCH"` ONLY when `--base` differs from the PR's `baseRefName`, or the PR's base has a merged PR

### 9. Report

Report only what needs the user's action, one short line each. Omit what went as planned.

1. Template items left for the author
2. `ISSUE_KEY` set and the ticket slot left empty → why
3. A skipped stack link → its install command
4. UPDATE mode: the derived title, when it differs from the PR's
5. Last line: the PR URL, followed by `(created)` or `(updated)`

## Rules

1. NEVER mark the PR ready for review
2. NEVER do anything beyond the push and the draft PR
3. A failed step: report the command and the first line of its error. Stop. NEVER retry. Last line: the PR URL if the PR exists, else `not-created`
