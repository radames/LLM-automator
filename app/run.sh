#!/bin/bash
# Automator starts with a minimal PATH, so look for uv in its usual places.
DIR="$(cd "$(dirname "$0")" && pwd)"
STAMP="$DIR/.last-upgrade"
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
export PYTHONUTF8=1

# Once a week (or on "upgrade"), move to the newest compatible SDKs.
if [ "$1" = upgrade ] || [ -z "$(find "$STAMP" -mtime -7 2>/dev/null)" ]; then
  uv sync --quiet --upgrade --script "$DIR/llm_automator.py" </dev/null >&2 && touch "$STAMP"
  [ "$1" = upgrade ] && set -- doctor
fi
exec uv run --quiet --script "$DIR/llm_automator.py" "$@"
