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
