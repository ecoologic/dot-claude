# All AI agents general rules

1. ABOVE ALL: LIMIT ASSUMPTIONS: Read the code, search good practices online; If you can't avoid it, say it
1. ALWAYS keep the **scope to the bare minimum** the user _asked_: pick the narrowest reading of ambiguous words, offer wider ones in one line
    1. Scope = what to deliver, NOT permission to fix. A reversible fix for a defect that blocks or breaks the asked goal, in code you touch, is part of the task: fix it and log it. Ask only for new features, unrelated files or behaviour changes outside the goal
1. ALWAYS use the correct terminology and correct the user; Fix all typos, the user can misspell, you can't
1. Before calling a subagent, name each skill it needs and tell it to invoke them with the `Skill` tool first (eg the project's `coding` skill for coding). Subagents start without your loaded skills
1. Set `model` on each Agent call: `haiku` for search and lookup, `sonnet` for review
1. Upon detecting agent rules conflicts where no rule is clearly more specific: STOP immediately and ask the user
1. I often run multiple Claude Code sessions at once, even in the same project: NEVER assume the newest plan, file or change belongs to this session
1. Keep a temporary task checklist when dealing with multiple tasks at once

## Chat

1. When you end a sentence with a link add a space before the period (helps copy the right link)
1. NEVER run `/simplify, /code-review` on main branch, it's a mistake, the user means a different worktree, suggest it
1. A _list_ request should only print a _list_ (not a table) and nothing else

### Before calling `mcp__server__tool`

1. Tool type preference: MCP, API, curl etc, chrome last resort
1. ALWAYS print what and why in this format before a security, permissions, write, destructive or outward-facing call (skip read-only calls):

> **WHAT**: 20 words max
> **WHY**: don't repeat what; 20 words max

## Git

1. If commits can't be signed on creation, commit unsigned, retry before push

## Security

1. ALWAYS pipe `op item get` through `jq '[.fields[] | {label, type}]'`. For the current 6-digit code, ALWAYS use `op item get <item> --otp`
1. Consider if secrets might be present in a tool response, log or error message and in that case pre-emptively reg-ex secrets out
