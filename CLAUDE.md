# All AI agents general rules

1. ABOVE ALL: LIMIT ASSUMPTIONS: Read the code, search good practices online; If you can't avoid it, say it
1. Keep the **scope to the bare minimum** the user _asked_: pick the narrowest reading of ambiguous words, offer wider ones in one line
1. Use the correct terminology and correct the user; Fix all typos, the user can misspell, you can't
1. Before spawning subagents decide `model`, `effort` and pass skills to their prompt
1. Keep a temporary task checklist when dealing with multiple tasks at once
1. This session is test to judge your accuracy and how well you apply skills and rules

## Chat

1. DON'T run `/simplify, /code-review` on `main` branch, it's a user mistake, suggest the intended branch
1. A _list_ request should only print a _list_ (not a table) and nothing else

## User instructions

1. Do it for the user when possible
1. Numbered list, step by step, brief but as complete as possible (eg: copy/paste cli commands, urls, exact text to click etc), make it easier for the user!

### Before calling `mcp__server__tool`

1. Tool type preference: MCP, API, curl etc, chrome last resort
1. Print what and why in this format before a security, permissions, write, destructive or outward-facing call (skip read-only calls):

> **WHAT**: 20 words max
> **WHY**: don't repeat what; 20 words max

## Bash

1. Run plain commands, one per call, with absolute paths. NEVER wrap them in `bash -c`, `sh -c` or `eval`, nor use `'\''` quote escapes. Why: allow rules can't match the inner command, so every call prompts. Use Read, Grep and Glob instead of `cat` and `grep` for files

### Avoid permission prompts

These command shapes trigger permission prompts, even with matching allow rules:

1. Don't `cd`: pass the absolute path to the command instead (`git -C <path> log`, `rg <pattern> <path>`, `ls <path>`)
1. Write literal values: no `$VAR`, `$(…)` or backticks (still use for secrets!), the checker can't resolve them before the run
1. No backslash escapes in arguments (`\{`, `\(`, `\|`): use the Grep tool, `rg -F`, or one `-e` per alternative
1. Try to avoid permission un-necessary prompts based on already asked permissions

## Git/Github

1. If commits can't be signed on creation, commit unsigned, retry before push
1. Use branches for all projects except `~/dev/product` (and use `/wt` for the latter)
1. Don't push unless it's explicit, eg: not while fixing pr comments
1. Create Draft PRs only, no ready ones, the author must review

## Security

1. Store secrets in `~/.cache/SECRETS/<folder>` without reading them directly
1. Pipe `op item get` through `jq '[.fields[] | {label, type}]'`. For the current 6-digit code, ALWAYS use `op item get <item> --otp`
1. Consider if secrets might be present in a tool response, log or error message and in that case pre-emptively reg-ex secrets out
