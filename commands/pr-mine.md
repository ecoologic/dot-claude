---
description: Run /code-review high --fix on this session's /wt worktree, in a headless Fable session with a fresh context, in the background
disable-model-invocation: true
allowed-tools:
  - Bash(~/.claude/skills/cp/scripts/session-wt.sh *)
  - Bash(cd *)
  - Bash(claude -p --model fable --effort high *)
  - Bash(git -C * status *)
model: haiku
---

# PR mine

Worktree: !`~/.claude/skills/cp/scripts/session-wt.sh ${CLAUDE_SESSION_ID} || true`

## Steps

1. The worktree line above is not an absolute path → print it verbatim and stop. Why: the script refused (no worktree, the main repo, or the default branch)
1. Run this ONE Bash call with `run_in_background: true`, `<WT>` = the worktree path:

```bash
cd "<WT>" && claude -p --model fable --effort high "/code-review high --fix"
```

1. Print `Review running in <WT>`, then end the turn
1. On the completion notice, print the review output verbatim
1. Run `git -C "<WT>" status --short` and print its output

## Rules

1. ALWAYS keep `cd` and `claude -p` in one call. Why: `cd` lasts only for that call, and the review needs the worktree as its cwd
1. NEVER commit, stage, push, stash or revert. Why: the user reviews the fixes
1. The review fails → report its output and stop. NEVER retry, NEVER add a permission flag
