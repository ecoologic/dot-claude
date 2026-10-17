---
description: Citation needed — find the original sources of the previous response and verify its accuracy
argument-hint: "[claim, topic or earlier message to check]"
allowed-tools: Read, Bash(grep *), Bash(rg *), Bash(git log *), Bash(git blame *), WebSearch, WebFetch
disable-model-invocation: true
---

# Citation needed

Verify the accuracy of the previous response. Find the original sources. Print only the report.

## Scope

| Argument | Checked material |
| --- | --- |
| empty | Previous response |
| a claim, topic, or file | Only the matching claims of the previous response |
| a reference to earlier context (eg "2 answers ago") | That earlier response or context |

1. Argument unclear or no match → ask, per the `ask-user-question` skill, then stop
1. NEVER check material outside the scope. NEVER add new claims

## Rules

1. Read-only. NEVER edit, write, or run a command that changes state
1. Extract each factual claim of the scope: names, numbers, paths, behaviours, versions, dates
1. Find a primary source for each claim: code, config, official docs, specification, vendor changelog
1. MUST open each source in this run and read the cited lines. NEVER cite from memory. Why: a recalled citation can be invented
1. Prefer the project files over the web when the claim is about the project
1. Web source → read the page for the version the response used. Put a versioned URL in the list when one exists. Why: docs change
1. NEVER default to agreement. A claim you cannot source stays unconfirmed. Why: this command exists to catch errors
1. NEVER list a source that contradicts a claim in the source list. Put the contradiction in the mistakes paragraph

## Report

Print only this, in this order. No title, no preamble, no follow-up offer.

```md
1. `<path>:<line>`
1. <url>

<Possible mistakes and corrections. 30 words max.>

<NN>% — <overall accuracy, 10 words max>
```

1. Source list: one numbered item per source, nothing else on the line. File sources carry `path:line`. Web sources carry the URL
1. Mistakes paragraph: omit it when no claim is wrong, unconfirmed, or outdated
1. Word caps are hard limits. Cut the least important text first
1. Last paragraph is always present

## Confidence score

| Score | Meaning |
| --- | --- |
| 90–100% | Each claim confirmed by a primary source read this run |
| 60–89% | Some claims confirmed from secondary sources, or minor errors |
| 30–59% | Key claims unconfirmed, or one key claim wrong |
| 0–29% | Main claims wrong or no source found |

1. The score covers the scope only
1. A wrong key claim caps the score at 59%. A wrong minor claim stays in the 60–89% band
