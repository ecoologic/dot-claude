---
description: List and be aware of the project instructions
allowed-tools: Bash(grep -n:*), Bash(~/.claude/commands/scripts/skill-frontmatters.sh)
---

# Read The Docs

1. Follow the active output style in both chat and docs: @~/.claude/output-styles/tech-english.md
1. Root `README.md` section headings are below; read a section only when the task needs it
    !`grep -n '^#' README.md || true`
1. Global rules: @~/.claude/CLAUDE.md
1. Global skill frontmatters are below
    !`~/.claude/commands/scripts/skill-frontmatters.sh`
1. Before you plan or edit in a package, read the package's `CLAUDE.md` and each frontmatter in the package's `.claude/skills/*/SKILL.md`
1. Before you start a task, invoke each skill whose description matches it and  each memory file whose `MEMORY.md` hook suggests it's relevant
