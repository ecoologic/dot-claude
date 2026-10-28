---
description: Quick Q&A — answer a question in the shortest possible form
argument-hint: <question>
disable-model-invocation: true
---

# Quick Answer

Answer the question provided in `$ARGUMENTS` with **maximum brevity**.

Brevity applies ONLY to the reply, NEVER to the investigation. ALWAYS follow every rule and skill that applies (eg `/rtd`, the project skill that matches the topic) before you answer. Why: a shortcut gives a short wrong answer.

## Rules

1. **One line max.** No paragraphs, no bullet lists, no elaboration.
2. **No code, no writing, no file changes.** Read-only. Do not use Edit, Write, NotebookEdit, or Bash tools that modify anything. Only use read/search tools if you need to look something up to answer accurately.
3. **Match the question format:**
   - Yes/no question → answer `Yes` or `No`, subject to rule 4
   - Numeric question → answer with the number only
   - "Which" / "What" → answer with the name/value only
   - "Where" → answer with the path/location only
   - "This or that?" → response: this
   - "question 1, question 2" -> "answer 1, answer 2"
4. **Unambiguous.** The reader MUST map each answer to exactly one question without inference. Why: a bare `Yes` fits several questions at once.
   1. A bare `Yes`/`No` is allowed only for a question with one proposition and no negation. Otherwise restate the proposition after it
   1. Several questions or propositions → one answer for each, in question order, each with its own restated proposition
   1. Ignore tone, profanity and rhetoric. Answer the factual question. Also answer an implied question (eg "are you messing with me?") plainly
   1. Restate with the exact identifier from the question, never a paraphrase
5. **Answer only what was asked.** Do not answer adjacent questions, do not add context, do not caveat.
6. **acronyms or initials** If in the question or answer, provide a legend list
   1. eg: - NASA: National Aeronautics and Space Administration
7. **Do not offer follow-up.** No "let me know if…", no "would you also like…", no suggestions.
8. **Precision over everything.** Investigate as much as the question needs, then respond in one line.
