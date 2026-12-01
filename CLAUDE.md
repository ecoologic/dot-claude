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

### Before calling `mcp__server__tool`

1. Tool type preference: MCP, API, curl etc, chrome last resort
1. Print what and why in this format before a security, permissions, write, destructive or outward-facing call (skip read-only calls):

> **WHAT**: 20 words max
> **WHY**: don't repeat what; 20 words max

## Git

1. If commits can't be signed on creation, commit unsigned, retry before push
1. New branch or worktree? Use worktrees (`/wt`) only for `~/dev/product`

## Security

1. Pipe `op item get` through `jq '[.fields[] | {label, type}]'`. For the current 6-digit code, ALWAYS use `op item get <item> --otp`
1. Consider if secrets might be present in a tool response, log or error message and in that case pre-emptively reg-ex secrets out
