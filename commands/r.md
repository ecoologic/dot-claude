---
description: Set a rule to follow for the rest of the session/plan
disable-model-invocation: false
model: sonnet
effort: medium
---

# Rule

1. Follow `$ARGUMENTS` as one or multiple rules for the rest of the session; if mixed with other info, extract only the rules
1. When a rule conflicts with an earlier rule, merge/dedup prioritising the new rule
1. Reply with only the diff of that edit, as a `diff` block, if there's other content, print last
1. Max 30 lines each rule, 20 is better
1. You can create sub-section for rules that can be grouped, order by topic

## When working on a plan

1. Add it to the "Rules" section
1. Add it to the "Verification" section
