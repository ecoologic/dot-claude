---
description: Treat the user's specific points as examples of a general rule, then apply that rule to the whole current work
argument-hint: <points the user addresses>
disable-model-invocation: true
---

# Rule: generalise the user's points

The points in `$ARGUMENTS` are examples. Why: the user names a few cases to teach a rule, not to limit the change.

1. Do each point as asked. Empty `$ARGUMENTS` → ask for the points, then stop
1. Per point, write the general rule in one line (condition → action). Merge points that share a rule
1. Apply each rule to every item of the current work: the deliverable in progress in this session. NEVER touch other files or projects
1. The user's explicit point beats the inferred rule. A rule that reverses an earlier user decision → ask first
1. Two plausible rules → apply the narrower one, flag `❗❗ASSUMPTION: <rule>; wider reading: <rule>❗❗`
1. Keep the rules active for later items of the same work. NEVER save them to memory or `CLAUDE.md` unless asked
1. Verify the way the current work verifies itself (tests, regeneration, read-back)
1. Report: the rules, then one table `Rule | Item | Applied or why not`. List only items that share the rule's subject
