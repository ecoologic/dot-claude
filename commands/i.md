---
description: Print session info
allowed-tools: [Bash(cd:*), Bash(git rev-parse:*), Bash(git branch:*), Bash(gh pr status:*), Bash(ls:*), Bash(grep:*), Bash(git fetch:*), Bash(git rev-list:*)]
model: haiku
---

# Info


1. FIRST, with NO tool call, print the bare path of _the worktree folder_ this session works in now (NOT main), nothing else.

1. In the same message, right after that line, make two Bash calls in parallel. NEVER use a subagent:
   1. `cd <path> && git rev-parse --path-format=absolute --show-toplevel --git-common-dir && git branch --show-current && gh pr status --json url --jq '.currentBranch.url // "none"'`
   1. `cd <path> && git fetch -q origin main && git rev-list --left-right --count HEAD...origin/main`
1. Only when the branch matches `<issue-key>-s<story-number>-ac<criterion-number>-<ac-slug>`: `grep -l '^issue-key: <issue-key>$' <main parent>/planning/*/story-<story-number>.md <main parent>/planning/*/epic.md`. Exactly one hit → its folder is `<epic-dir>`: `ls <epic-dir>/epic*.md <epic-dir>/story-<story-number>.md <epic-dir>/story-<story-number>-*.md`
1. When the calls return, print this list, `~`-prefixed paths, `none` when empty. NOTHING else:

   - Plan: <this session's plan-mode file; NEVER guess from `~/.claude/plans/`>
   - Branch: <branch>
   - PR: <link>
   - Artefacts: <one path per `ls` hit>
   - `origin/main ahead <right>, <branch> ahead <left>`
