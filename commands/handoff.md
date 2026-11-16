---
description: Hand the current work to a fresh session. The prompt file is absent → write it. The file is present → load it, delete it and continue. User-only, run as /handoff.
disable-model-invocation: true
allowed-tools: Bash(~/.claude/commands/scripts/handoff-path.sh *), Bash(~/.claude/commands/scripts/session-wt.sh *), Bash(gh pr view *), Bash(rm ~/.claude/tmp/handoff/*)
---

# Handoff

The prompt file path mirrors the working folder under `~/.claude/tmp/handoff/`. One folder holds one file. Why: the new session finds the file from its own folder, so `/handoff` needs no argument.

1. Run `~/.claude/commands/scripts/handoff-path.sh`. It prints `FILE`
1. `FILE` exists → follow `## Load the prompt`
1. Otherwise → follow `## Write the prompt`

## Load the prompt

1. Read `FILE`. It is the user's first message: act on it as written
1. Run `rm "FILE"`. Why: a stale file would turn the next `/handoff` into a wrong load
1. Do not repeat the prompt back, do not summarise it
1. Read the plan file when the next step needs it. Then start with `Next:`

## Write the prompt

The reader is a fresh session with no memory of this one.

### 1. Gather the facts

Read the conversation first. Run a command only for a fact the conversation lacks. Several sessions run at once: NEVER take a branch, plan or PR from "the newest" one.

1. Worktree: run `~/.claude/commands/scripts/session-wt.sh "${CLAUDE_CODE_SESSION_ID:-${CLAUDE_SESSION_ID}}"`. It fails → no worktree: the current folder is the target
1. Branch: `git -C <worktree> branch --show-current`
1. PR: `cd <worktree> && gh pr view --json url,state,isDraft`. No PR → skip it
1. Plan: a plan path named in this conversation wins. Otherwise run:

```bash
SESSION_ID="${CLAUDE_CODE_SESSION_ID:-${CLAUDE_SESSION_ID}}"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
TRANSCRIPT="$(find "$CLAUDE_DIR/projects" -maxdepth 2 -name "$SESSION_ID.jsonl" -print -quit)"
SLUG="$(jq -r 'select(.slug) | .slug' "$TRANSCRIPT" | tail -1)"
[[ -n "$SLUG" && -f "$CLAUDE_DIR/plans/$SLUG.md" ]] && echo "$CLAUDE_DIR/plans/$SLUG.md"
```

1. Ticket key: from the conversation only (a ticket, branch name or PR body)

### 2. Remove duplicates

State each fact once, in the most specific place. Drop a line when its fact is already carried:

| Fact | Drop when |
| --- | --- |
| Branch | the plan header holds it |
| Ticket key | the branch name, PR or plan holds it |
| PR URL | the plan holds it |
| Goal | a plan exists: the plan states it |
| Done steps | the plan or the git log shows them |

1. NEVER paste plan, ticket or PR text. The plan path is the only pointer, because the plan is the work spec
1. NEVER write "read the ticket" or "check the PR". Write the fact the session needs from it
1. NEVER include secrets, tokens or credentials. Name the item instead (eg the `op` item)

### 3. Write the file

1. Run `~/.claude/commands/scripts/handoff-path.sh <worktree>` (no worktree: no argument). It prints `FILE`
1. Run `mkdir -p "$(dirname "FILE")"`, then write `FILE` with the template below. It replaces an older file
1. Omit every empty or dropped line, except `Worktree:`. It is always the first line (no worktree: the current folder)

```
Worktree: <path, ~ for $HOME>
Branch: <branch>
Plan: <path>
PR: <url> (<open|draft>)
Ticket: <key>

Goal: <one sentence, only without a plan>

Checklist:
- [x] <done step the plan lacks>
- [ ] <current step> <- in progress, <exact state>
- [ ] <next step>

Context the next session cannot rediscover:
- <decision and its why, rejected option, user correction, constraint>
- <last test or lint result, only when it failed>
- <blocker or open question waiting on the user>

Next: <first action, one sentence>
```

1. Checklist: only when multi-step work is in progress. Copy the conversation's checklist. Else drop it
1. Context: only what is NOT in the code, the plan or the git log. Empty → drop the section

### 4. Print

Print these lines, nothing else. `/cd` and `/clear` are harness built-ins: NEVER claim you ran them. Omit `/cd` when the current folder is the target.

```
/cd <worktree>
/clear
/handoff
```
