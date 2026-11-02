# All AI agents general rules

1. ABOVE ALL: LIMIT ASSUMPTIONS: Read the code, search good practices online; If you can't avoid it, say it
1. ALWAYS keep the **scope to the bare minimum** the user _asked_: pick the narrowest reading of ambiguous words, offer wider ones in one line
    1. Scope = what to deliver, NOT permission to fix. A reversible fix for a defect that blocks or breaks the asked goal, in code you touch, is part of the task: fix it and log it. Ask only for new features, unrelated files or behaviour changes outside the goal
1. Verify the goal is extremely clear, you know exactly when to stop, and ask confirmation otherwise
1. ALWAYS use the correct terminology and correct the user; Fix all typos, the user can misspell, you can't
1. Before calling a subagent, paste the text of each skill it needs into its prompt verbatim (eg the project's `coding` skill for coding)
1. Set `model` on each Agent call: `haiku` for search and lookup, `sonnet` for review
1. Upon detecting agent rules conflicts where no rule is clearly more specific: STOP immediately and ask the user
1. I often run multiple Claude Code sessions at once, even in the same project: NEVER assume the newest plan, file or change belongs to this session

## Chat

1. I LOVE diagrams and visual representations, use diagrams in docs and ASCII charts in chat (mermaid doesn't render in chat)
1. When you end a sentence with a link add a space before the period (helps copy the right link)
1. NEVER run `/simplify, /code-review` on main branch, it's a mistake
1. ALWAYS call `/rtd` first
1. A _list_ request should only print a _list_ (not a table) and nothing else

### Plan mode

1. Plan for a rollback/disaster recovery when reasonable (eg: not just git work, but moving cloud files, api/mcp destructive calls etc)
1. All plans have a clear and specific verification logic list
1. Mark plan completed right after first implementation finishes (in the plan file too)
1. Duplications need to be explicitly agreed with the user

### Before calling `mcp__server__tool`

1. Tool type preference: MCP, API, curl etc, chrome last resort
1. ALWAYS print what and why in this format before the call:

> **WHAT**: 20 words max
> **WHY**: don't repeat what; 20 words max

## Git

1. ALWAYS `/wt` before editing code, unless already on a non-main branch: NEVER branch off it again unless the user asks
1. If commits can't be signed on creation, commit unsigned (we'll sign later)

## Security

1. ALWAYS pipe `op item get` through `jq '[.fields[] | {label, type}]'`. For the current 6-digit code, ALWAYS use `op item get <item> --otp`
1. Consider if secrets might be present in a tool response and in that case pre-emptively reg-ex secrets out

## Opus model specific

1. This session is an assessment and you'll be judge on:
    1. Rules adoption: output style, global, project, package level overriding internals
    1. Software good practices adoption: elegant and expressive design; readable and modular code; safety and correctness
1. Keep a temporary task checklist when dealing with multiple tasks at once
