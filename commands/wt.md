---
description: Create a sibling git worktree named <project>--<branch-last-segment>, off an updated main
argument-hint: <branch-name>
model: haiku
---

# Create Git Worktree

Create a git worktree as a sibling of the main repository, in the folder `{project}--{branch-last-segment}`.

Branch name: `<JIRA-KEY>/<slug>` or `<slug>`. NEVER add a type prefix (eg `docs/`, `fix/`, `feat/`). Why: `/pr-draft` reads the issue key from the start of the branch name.

Examples, project folder `product`:

| Command | Folder | Branch |
| --- | --- | --- |
| `/wt login` | `product--login` | `login` |
| `/wt PROP-123/story-1-ac-2-email-format` | `product--story-1-ac-2-email-format` | `PROP-123/story-1-ac-2-email-format` |

## Steps

### 1. Resolve the paths

1. Run the block below. It fails → the current directory is not in a git repository. Stop.

```bash
MAIN_REPO_DIR="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
```

1. No `<branch-name>` → follow `## Find a missing branch name`. It sets `<branch-name>` or stops.
1. Run the block below:

```bash
BRANCH="<branch-name>"
WORKTREE_DIR="$(dirname "$MAIN_REPO_DIR")/$(basename "$MAIN_REPO_DIR")--${BRANCH##*/}"
```

1. `WORKTREE_DIR` exists → NEVER overwrite it. `<branch-name>` was passed → store it per step 4's store item, report it and stop. `<branch-name>` was found → it is a guess: print both values, ask the user to confirm, and on a yes store it, report it and stop. Anything else → stop.
1. The calling command got the user's yes for this worktree in this run, and passed `<branch-name>` → skip the next item. A found branch name ALWAYS needs the next item: it is a guess.
1. Print `WORKTREE_DIR` and `BRANCH`. Ask the user to confirm, and whether to run `scripts/setup-worktree.sh` when the worktree has it. Anything but a yes → stop.

### 2. Update main

1. Run `git -C "$MAIN_REPO_DIR" fetch origin`.
1. `git -C "$MAIN_REPO_DIR" branch --show-current` prints `main` → run `git -C "$MAIN_REPO_DIR" merge --ff-only origin/main`.
1. Otherwise → run `git -C "$MAIN_REPO_DIR" fetch origin main:main`.

### 3. Create the worktree

1. The local branch exists (`git -C "$MAIN_REPO_DIR" show-ref --verify --quiet "refs/heads/$BRANCH"`) → run `git -C "$MAIN_REPO_DIR" worktree add "$WORKTREE_DIR" "$BRANCH"`.
1. Otherwise → run `git -C "$MAIN_REPO_DIR" worktree add -b "$BRANCH" "$WORKTREE_DIR" main`.

### 4. Report

1. Store `WORKTREE_DIR` for this session. `/cp` reads it. An empty session ID skips it:

```bash
SESSION_ID="${CLAUDE_CODE_SESSION_ID:-${CLAUDE_SESSION_ID}}"
if [[ -n "$SESSION_ID" ]]; then
  STORE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/tmp/wt"
  mkdir -p "$STORE_DIR" && printf '%s' "$WORKTREE_DIR" > "$STORE_DIR/$SESSION_ID"
fi
```

1. Print `WORKTREE_DIR` and `BRANCH`.
1. Print `/cd <WORKTREE_DIR>` for the user to type. `/cd` is a harness built-in. NEVER claim you ran it.
1. `$WORKTREE_DIR/scripts/setup-worktree.sh` exists and the user said yes to it in step 1 → run it from `WORKTREE_DIR`.

## Find a missing branch name

Several sessions run at once, often in the same repository. The newest worktree, branch, store file or history line often belongs to another session.

1. Run `~/.claude/commands/scripts/session-wt.sh "${CLAUDE_CODE_SESSION_ID:-${CLAUDE_SESSION_ID}}"` first. It prints a path → this session already has a worktree: the one `/wt` stored, the linked worktree the session runs in, or the one worktree its tool calls name. Store it per step 4's store item, report it and stop. The script refuses the main repo and the default branch.
1. Collect candidates from these sources only, and note the source of each:
    1. Context: branch names, ticket keys, worktree paths and plan or story `branch` headers in this conversation
    1. History: this session's transcript. It also holds tool output, so it keeps branches lost in compaction:

    ```bash
    SESSION_ID="${CLAUDE_CODE_SESSION_ID:-${CLAUDE_SESSION_ID}}"
    TRANSCRIPT="$(find "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects" -maxdepth 2 -name "$SESSION_ID.jsonl" -print -quit)"
    grep -oE "($(basename "$MAIN_REPO_DIR")--|/wt |checkout -b |switch -c |worktree add -b )[A-Za-z0-9._/-]+" "$TRANSCRIPT" | sort | uniq -c
    ```

    1. Memory: auto memory in context, and `MEMORY.md` under `~/.claude/projects/<MAIN_REPO_DIR with / and . as ->/memory/`. Memory spans sessions, so a hit is a weak candidate
1. Drop this file's example names (`login`, `story-1-ac-2-email-format`) and plain words (eg `worktree`). The transcript holds this file's text too.
1. Empty session ID → skip the session script and history. NEVER read another session's store file or transcript.
1. A `<project>--<suffix>` folder name holds only the last branch segment → map it with `git -C "$MAIN_REPO_DIR" branch --list "<suffix>" "*/<suffix>"`.
1. NEVER rank or pick candidates by recency, file time or list order. Recency says nothing about which session owns a branch.
1. Pick by evidence:
    1. One candidate → use it as `<branch-name>`. Print its source.
    1. Two or more → list each with its source. Ask the user to pick one. Wait.
    1. None → ask the user for the branch name. Wait.

## Rules

1. NEVER create symlinks, copy files, or clean anything up.
1. NEVER run the setup script without the user's yes from step 1, or from the calling command.
1. A command fails → report the command and its error. Stop. NEVER retry.
