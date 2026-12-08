---
description: Expand a working plan with decisions
disable-model-invocation: true
---

# Plan extend

From here on, we will extend the existing plan in progress, going more in details and clarifying some points.

## Rules

1. Logic duplication is not allowed. Reuse and if needed adapt the existing code to extract and reuse shared logic. Spawn subagents to find candidates
1. Subagents: check what skills can help the implementation and instruct subagents for their use

## Expand each step

1. Plan to use subagents for the implementation, rearrange steps if desirable
1. Make each step concrete: files, commands, worktrees, inputs, outputs, owner (main agent or subagent)
1. Plan a rollback or disaster recovery. Git and tools with history are implied, focus on other changes like cloud, API or MCP calls

## Ensure these sections are present

1. Relevant code changes UML with mermaid: sequence or class, or both. Use the `uml-diagram` subagent
1. Open weaknesses and risks: List with t-shirt size evaluation
1. Rules: collected during the plan (see `/r` command)
1. Verification: also includes rules, end-to-end and step by step
1. Decision record: chronological list newer first

## Cleanup

Run the branches in parallel. Inside a branch, run the steps in order. Only the main agent starts subagents.

For each repo-branch the plan implemented:

1. Skip the branch if it is `main`. Report the skip
1. Start a subagent for `/simplify`. Give it the worktree path. Tell it to invoke the `simplify` skill with the `Skill` tool first, and to touch this worktree only
1. After the previous step ends, start a new subagent for `/code-review`. Set `model: opus` and `effort: high`. Give it the worktree path. Tell it to invoke the `code-review` skill with the `Skill` tool and the args `high --fix`
1. After the previous step ends, run the Verification section again
1. Print one line per branch for the user to run: the worktree path, then `/recommit`. Do not run it

## After implementation

1. Mark the plan completed now. Do it in the plan file too
1. Note that the UMLs can be re-used in the PR description

## Plan ending

1. End the plan with these three steps, in this order: `/recommit`, `/push`, `/pr-draft`
1. Do not run them. The user runs each one
1. `/recommit` is the line printed in Cleanup step 5. Do not repeat it
