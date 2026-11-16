---
name: planning
description: MUST use in every planning session, before writing or presenting any plan, including Plan Mode (EnterPlanMode, ExitPlanMode), when the user asks to plan, design an approach or write a plan file, even if the user does not say "plan mode".
---

# Plan mode

1. Plan for a rollback/disaster recovery when reasonable (eg: not just git work, but moving cloud files, api/mcp destructive calls etc)
1. Mark plan completed right after first implementation finishes (in the plan file too)
1. Duplications need to be explicitly agreed with the user
1. Plan for subagents and instruct them to use the relevant skills for the job

## Extra plan sections

1. Relevant UML with mermaid: sequence or class, or both
1. Open weaknesses: List ordered by importance, starts with t-shirt size evaluation
1. Verification: e2e and step by step
1. Decision record: chronological list
