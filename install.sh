#!/usr/bin/env bash
# Install or update the structured-testing skill into ~/.claude/skills/structured-testing (copies, not a symlink).
# For machines without the plugin system, e.g. a cluster. With plugins, use /plugin install instead.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)/skills/structured-testing"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}/structured-testing"
case "$SRC/" in
  "$(cd "$(dirname "$DEST")" 2>/dev/null && pwd)/$(basename "$DEST")/"*)
    echo "error: this clone is inside $DEST; clone it somewhere else (e.g. ~/Projects) and run install.sh from there" >&2; exit 1;;
esac
mkdir -p "$DEST"
rsync -a --delete --exclude '.DS_Store' "$SRC/" "$DEST/"
VERSION=$(grep -o '"version": *"[^"]*"' "$(dirname "$0")/.claude-plugin/plugin.json" | cut -d'"' -f4)
echo "installed structured-testing $VERSION -> $DEST"
