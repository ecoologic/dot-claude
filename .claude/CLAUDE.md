# CLAUDE.md

This is a public repo, never commit secrets and security issues.

## What this repository is

This is `~/.claude` — the global Claude Code configuration directory, version-controlled so skills, commands, output styles and global rules persist and sync across machines. It is **not** an application codebase: there is nothing to build, lint, or test. The directory also holds Claude Code's own runtime state (sessions, logs, caches, history), but that state is intentionally untracked.

Don't confuse this repo's own conventions with rules for *every* project. The top-level `../CLAUDE.md` is the global rules file loaded into every Claude Code session on this machine, regardless of project — treat it as a shared contract, not something to edit casually. This nested `.claude/CLAUDE.md` (the file you're reading) holds guidance specific to editing *this* repository.

## What's tracked vs. runtime state

`.gitignore` at the repo root ignores everything by default and then explicitly un-ignores the tracked set:

- `CLAUDE.md`, `README.md`, `LICENSE`, `.gitignore`, `settings.json.example`, `A-COMMANDS-GUIDE.md`
- `agents/**` — custom subagent definitions
- `commands/**` — custom slash commands
- `skills/**` — custom skills, except `skills/.trash/**` and `skills/synced/**`
- `output-styles/**` — selectable writing styles
- `.claude/CLAUDE.md` — this file; `.claude/commands/**` and `.claude/skills/**` hold repo-scoped equivalents (eg `find-skills`, `skill-creator`)
- `old/**` — deprecated commands kept for reference, not loaded by Claude Code

Everything else at the repo root is Claude Code's own generated state; never commit, clean, or treat it as source. It regenerates on its own.

When adding a new tracked category (e.g. a new top-level folder of shared config), update the `.gitignore` allowlist accordingly — the deny-by-default pattern only surfaces files you explicitly un-ignore.

- NEVER commit in this repo, never offer a worktree, `~/.claude` git is managed only by the user

## Architecture: skills, commands, output styles

- **`skills/<name>/SKILL.md`** — standing behavioral rules, auto-applied based on the `description` frontmatter matching the task at hand (e.g. `ask-user-question`, `diagrams`, `authoring-skills`). Each has YAML frontmatter with `name` and `description` — the description is what triggers the skill, so it must state clearly *when* it applies ("MUST use for...", "MUST USE when...").
- **`commands/<name>.md`** — explicit slash commands invoked by name (`/wt`, `/nope`, `/q`, `/rtd`, `/pr-draft`). Frontmatter includes `description` and, when the command takes input, `argument-hint`; it may also carry `allowed-tools`, `model`, and `effort`. Commands are step-by-step procedures (see `wt.md`'s numbered implementation steps), whereas skills are principles and constraints.
- **`output-styles/<name>.md`** — selectable writing styles. Frontmatter has `name`, `description`, and `keep-coding-instructions`.
- **`old/commands/`** — retired commands kept for historical reference. Not wired into Claude Code; don't resurrect without checking whether the workflow they encode still applies.

## Conventions when authoring skills/commands

These are patterns observed across the existing files — follow them for consistency:

- Frontmatter is minimal: `name`/`description` for skills, `description`/`argument-hint`/`allowed-tools` for commands as needed.
- Body style favors numbered lists over prose (per `output-styles/asd-ste100.md`: "Prefer numbered lists and tables over prose", "NEVER use bold as header sections").
- Directives are plain imperatives plus a short why. Reserve `ALWAYS`/`NEVER`/`MUST` for safety rules, irreversible actions, and rules a test showed Claude skips.
- Commands that shell out (like `wt.md`) spell out exact commands step-by-step rather than describing intent loosely, since they're meant to be followed literally.

## Harness commands

1. Built-in slash commands (eg `/cd`, `/clear`, `/compact`, `/model`, `/add-dir`; full list: https://code.claude.com/docs/en/commands) belong to the harness: only the user runs them, except the few listed as skills (eg `/init`, `/security-review`)
1. A step that needs a user-only built-in: NEVER claim you ran it; print the exact line to type (eg `/cd ~/dev/p-foo`), then wait
