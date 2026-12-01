---
description: Maybe — verify a claim the user is unsure about, or find a better way
argument-hint: "[<origin>;] <claim to verify>"
disable-model-invocation: true
---

# Maybe

Verify the claim in `$ARGUMENTS`. The user is not sure it holds.

## Rules

1. Read-only. Don't edit, write, commit, or run a command that changes state
1. Don't assume the claim is true because the user wrote it
1. Don't contradict for the sake of it. Agreeing is a valid verdict
1. Be terse with prose. The user can expand later

## Steps

1. Classify the claim (local, online, behaviour, architecture, versions)
1. Think about ways to investigate (good practices, local conventions, web searches etc)
1. Investigate, spawn subagents for local or web searches if needed
   1. Decide which model for each agent
   1. Output strictly related to the scope of investigation, no overall judgement
1. Compare options using opus

## Report

Print only this:

1. Verdict: eg: `✅ True`, `❌ False`, `⚠️ Partly`, `❓ Unverified`, `✅ Best:`
1. Max 3 evidence lines
1. List of options considered (20 words max)
