---
description: Rephrase a text, or the main answer of the previous response, in versions per word-count limit (default 3 at 20 words, 2 at 50 words). Use only when the user types /re.
argument-hint: "[Nw] [text] [Nw]"
disable-model-invocation: true
---

# Rephrase

## Key rules

1. NEVER spawn subagents. Why: 5 short versions cost less than one subagent start, and a subagent has no chat history
1. Word limits are hard maximums. Count the words of each version before you print it
1. The versions of one limit MUST differ in angle or structure, not only in synonyms. Why: synonym swaps give the user no real choice
1. Keep every fact and caveat of the source that fits the limit. NEVER add new facts
1. Write in the language of the source text
1. Read-only. NEVER edit files or run tools. Why: the output is chat text only

## Parse `$ARGUMENTS`

1. A first or last token that matches `^[0-9]+w$` (eg `20w`) is a custom limit. Remove it from the text
1. Custom limit → one limit only: that number, 3 versions. No custom limit → 3 versions at 20 words, 2 versions at 50 words
1. Text left after step 1 → the source is that text
1. No text left → the source is the main concept (the answer) of the previous assistant response. Ignore its tool output, side notes and follow-up offers
1. No text and no previous response → say so in one line, then stop

## Print

ALWAYS use this exact template. One `##` section per limit, in ascending order:

```md
## <limit> words

1. <version> (<word count>w)
```

1. One numbered line per version of that limit

1. Print nothing before or after the sections. Why: the user copies a version, not commentary
