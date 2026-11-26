---
name: explain
description: MUST use when the user says "explain", "eli5" or "I don't get it" instead of answering, even with no slash. Includes an `AskUserQuestion` answer typed as "explain" (Other field) and a request to explain the previous message. Gives a plain-language ELI5 (Explain Like I'm 5) of the last question or message, then re-asks if a question was open. NOT for pros and cons (`/pros-cons`) and NOT for new research.
argument-hint: "[focus]"
---

# Explain

The user did not understand the last message or question. Re-explain it in plain words. Don't answer it for them. Why: the user decides.

## Trigger

1. An `AskUserQuestion` answer that is `explain`, `/explain` or starts with either (eg `explain D2`) → the source is that question. Why: the dialog sends typed text back as a plain answer. The harness does not run a slash command there
1. A chat message `explain`, `/explain` or `eli5` → the source is the last assistant message
1. A focus after the word (eg `explain the rebase part`) → explain only that part

## Source

1. Question dialog → its question, options, descriptions and `preview` text
1. Else → the last assistant message before the user's message
1. Unsure → the last assistant message
1. Don't research again. Use the conversation. One lookup (`Read`, `Grep`) is allowed only when a term in the source cannot be explained from the conversation. Why: the user wants the same message re-explained, not new facts

## Write

1. Plain words. Define an unavoidable term in 5 words max
1. One everyday analogy, 25 words max. Skip it when none fits honestly. Why: a forced analogy misleads
1. 120 words max in total. A source with several options → 20 words max per option
1. Keep the source's option letters and labels. Don't change its meaning
1. Don't pick for the user. The source had a recommended option → repeat it and mark it `original recommendation`
1. The source is wrong or unclear → say so in one line

```md
## In one line
<what the source says or asks: 20 words max>

## Think of it like
<analogy: 25 words max>

## Breakdown

1. Only when for a sentence or a paragraph: break it down in smaller pieces and explain each

## What it means for you
1. <Option A>: <plain words>
```

1. A source with no options → replace `What it means for you` with `Why it matters`: 2 sentences max

## After

1. Source was a question dialog → call `AskUserQuestion` again with the same question, header, labels, order and `multiSelect`. Why: the user can now answer with the same options
1. Source was a question dialog → add the line `To add context, pick Other and type your choice plus the context.` before the call. Why: the user may need to qualify the answer after the explanation
1. An `Other` answer after `explain` → read it as a choice plus context. Apply the choice. Use the context as a constraint. No choice in it, or the context rules out every option → say so in one line and re-ask
1. Source had 2 or more options → add the last line `Want pros and cons? Type /pros-cons.` Why: `/pros-cons` is user-only, Claude cannot call it
1. Source made a checkable claim and has no options → add the last line `Unsure it is true? Type /m <claim>.` Why: `/m` is user-only and read-only. It verifies, `explain` does not
1. Source was chat → end the turn. Don't ask a question
1. Second `explain` on the same source → go simpler: fewer words, a different analogy, one line asking which part is unclear
