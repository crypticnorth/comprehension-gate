#!/usr/bin/env bash
# Comprehension Gate — optional nudge hook.
#
# Prints a reminder if any lesson ledger under ./learning/ still has the gate
# PENDING. Wire it via hooks/hooks.json.example (SessionStart / SessionEnd) if
# you want the nudge — /teach works perfectly well with no hook at all.
#
# Honest limit: a hook cannot technically block a session from ending. It only
# prints a loud reminder. The gate is enforced by the assistant's behavior.
set -euo pipefail

DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}/learning"
[ -d "$DIR" ] || exit 0

pending="$(grep -rilE 'Comprehension:[[:space:]]*pending' "$DIR" 2>/dev/null || true)"
if [ -n "$pending" ]; then
  echo "🧭 Comprehension Gate — lesson(s) with the gate still PENDING:"
  printf '%s\n' "$pending" | sed 's/^/   - /'
  echo "   Resume with /teach to close the gate (or /teach <scope> to start a new lesson)."
fi
exit 0
