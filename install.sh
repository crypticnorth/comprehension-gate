#!/usr/bin/env bash
# Comprehension Gate — copy-installer (macOS / Linux / WSL / Git Bash).
#
# Copies the skill into a target project's .claude/ directory. Use this if you
# are NOT installing via the Claude Code plugin marketplace.
#
# Usage:
#   ./install.sh                 # install into the current directory's project
#   ./install.sh /path/to/project
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$(pwd)}"
DEST="$TARGET/.claude"

if [ ! -d "$TARGET" ]; then
  echo "✗ Target project directory does not exist: $TARGET" >&2
  exit 1
fi

echo "→ Installing Comprehension Gate into: $DEST"
mkdir -p "$DEST/commands" "$DEST/agents" "$DEST/rules" "$DEST/templates"

cp "$SRC/commands/teach.md"                 "$DEST/commands/teach.md"
rm -rf "$DEST/agents/sage"
cp -R "$SRC/agents/sage"                    "$DEST/agents/sage"
cp "$SRC/rules/teaching-protocol.md"        "$DEST/rules/teaching-protocol.md"
cp "$SRC/templates/lesson-template.md"      "$DEST/templates/lesson-template.md"
cp "$SRC/templates/lesson.html"             "$DEST/templates/lesson.html"

mkdir -p "$TARGET/learning"

echo "✓ Installed."
echo
echo "Next:"
echo "  • Run  /teach            in this project to start a lesson on your latest change."
echo "  • Or   /teach <scope>    (a task id, a commit range, a topic, or a file)."
echo "  • Lessons are written to ./learning/<slug>.md and ./learning/<slug>.html"
echo
echo "Optional nudge hook: copy hooks/teaching.sh to .claude/hooks/ and merge the"
echo "snippet from hooks/hooks.json.example into .claude/settings.json (point the"
echo "command at .claude/hooks/teaching.sh)."
