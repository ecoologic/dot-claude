---
description: Collect open concerns from the transcript and append them sized, as a table, to the plan
disable-model-invocation: true
---

# Plan debrief

Do not run `/simplify`, `/code-review`, `/recommit`, `/push` or `/pr-draft`. Read their results from the transcript.

## Steps

1. Collect the open concerns from the transcript. Drop addressed items and duplicates. Sources, none left out:
   - Open weaknesses and risks of the plan
   - Not-addressed items of the `/simplify` report
   - Not-addressed items of the `/code-review` report
   - Issues that came up during the implementation
1. Group the concerns by repo-branch. Inside a branch with more than 10 concerns, split by file or module
1. Start one subagent per group to size it. Set `model: sonnet` and `effort: medium`. Only the main agent starts subagents
1. Give each subagent: the worktree path, its concerns with the transcript excerpt of each, and the scale below. Subagents cannot see the transcript. Tell them to read the final code and check that each concern still holds there. Tell them to mark a concern as resolved, with the evidence, when the final code already fixes it, and to size only the open ones. Tell them to change no file
1. Merge the results. Drop the resolved concerns. Sort the remaining rows by impact, highest first, and number them from 1
1. Append the table below to the bottom of the plan file, under a `## Final review` section. If the section exists, replace it. Do not print the table

## Size

Write `impact/size`, each as `S`, `M`, `L` or `XL`, for example `XL/S`.

1. Impact: harm if the concern stays open
1. Size: effort to fix the concern

## Table

| # | impact/size | type | description |
|---|-------------|------|-------------|

1. Type: `weakness`, `simplify`, `review` or `implementation`
1. Description: one short line, 15 words max
