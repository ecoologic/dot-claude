#!/bin/sh
# Prints the name and description of each global skill, headed by its file path.
awk 'FNR==1{c=0; k=0; print "== " FILENAME} /^---$/{c++; next} c==1 && /^[A-Za-z_-]+:/{k = ($0 ~ /^(name|description):/)} c==1 && k' "$HOME"/.claude/skills/*/SKILL.md
