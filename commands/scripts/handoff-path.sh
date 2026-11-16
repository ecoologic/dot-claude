#!/usr/bin/env bash
# Print the handoff prompt path for a working folder. The path mirrors the folder under a separate root,
# so /handoff needs no argument: the new session finds the file from its own folder.
# One folder holds one file: a new handoff replaces the old one.
# Usage: handoff-path.sh [folder]   default: git top level of the current directory, else the current directory
set -euo pipefail

root="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/tmp/handoff"
dir="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
# pwd -P resolves symlinks (eg macOS /var → /private/var), so both sessions compute the same key
printf '%s%s/handoff.md\n' "$root" "$(cd "$dir" && pwd -P)"
