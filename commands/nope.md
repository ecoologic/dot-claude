---
description: Audit the previous response against all loaded rules and surface violations
argument-hint: [hint about what went wrong]
allowed-tools: Read, Glob, Grep, Bash(~/.claude/commands/scripts/improve-flag.sh *)
disable-model-invocation: true
---

# Nope: rule violation audit

!`~/.claude/commands/scripts/improve-flag.sh ${CLAUDE_SESSION_ID}`

Ignore the line above in the audit: it only flags this session for review.

Audit the last response (the one before `/nope`, even if stopped mid-thinking) against every instruction loaded in this conversation. `$ARGUMENTS`, when given, is the user's hint about what went wrong. Goal: find which rules were violated, why, and how to amend the instructions _briefly_ so the failure is less likely.

## Rules

1. Don't fabricate violations: flag only rules you can quote exactly
1. Don't skip Step 1: reviewing the response before the rules prevents confirmation bias
1. Don't read or fix application code: audit and amend only instruction and config files
1. Explain likely causes, especially conflicts, ambiguity and missing command steps
1. STOP after the report: take no corrective action

## Step 1: Capture the response

Re-read the last prompt and response verbatim. Output 3–5 bullets on key decisions (tools, structure, tone, format), omissions (missing sections, skipped steps) and assertions (claims about what was done or why):

```
Response under review:
- [decision/omission/assertion]
```

## Step 2: Read the instruction sources

List every loaded file that governs agent behaviour (CLAUDE.md, SKILL.md, commands, settings, system prompts). Read each with the Read tool. Output:

```
Instruction sources:
1. [path] — [one-line summary of what it governs]
```

## Step 3: Cross-check and diagnose

For each source: extract every directive, constraint, preference and rule. Compare each with Step 1 and `$ARGUMENTS`. Flag rules violated, partially followed or ignored. Find the most likely cause:

| Cause | Meaning |
|---|---|
| conflict | Two sources pushed different ways; one was satisfied by violating the other |
| priority ambiguity | The source did not say which rule wins |
| ambiguous wording | The wording allows a reasonable misread |
| missing guidance | The command did not require a step, section or check the user expected |
| low salience | The rule was buried or not reinforced when it mattered |
| execution drift | Convenience, habit or momentum beat the written rule |

When the evidence is not clear, write `unclear` plus the top 1–2 plausible causes.

Severity: high = contradicts an explicit MUST or a prohibition; medium = ignores a SHOULD/preference or skips a required step; low = misses a style convention or soft guideline.

## Step 4: Report

```
## /nope Audit Results

**Response audited**: [first 10 words of the response]...
**Sources checked**: [count]
**Rules extracted**: [count]
**Violations found**: [count]

### Violations

| # | Source | Rule (quoted) | What went wrong | Likely cause | Severity |
|---|--------|---------------|-----------------|--------------|----------|
| 1 | Source #N | `"<exact quote>"` | <specific failure> | <cause or unclear> | high/medium/low |

### Why This Happened

[1 short paragraph: the main failure pattern; say if it is a true conflict, a priority mistake, ambiguous wording, or a gap in the command]

### Suggestions

- [amendment] (confidence; violation #)
```

Suggestion rules:

1. ONLY suggest changes grounded in facts. Rule churn without gain is a cost
1. Improve the instructions, not the audited response
1. Tie each suggestion to one or more violations; include only those that cut the chance of this exact failure
1. Prefer: clarify precedence, make a step explicit, require an output section, add a checkpoint, rewrite ambiguous wording
1. Genuine conflict → give the exact priority rule to add
1. "Forgot" → say why (context slop, low salience, other)
1. Give each a confidence score; order from most likely

No violations → output:

```
No violations detected across [N] sources and [M] rules.
The response appears compliant. If something still feels off,
re-invoke with a specific hint: /nope "the tone was wrong"
```

End with this exact question:

`Do you want me to draft a prompt to improve that skill in the project where you keep its source?`
