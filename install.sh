#!/bin/bash
# Usage: ./install.sh [claude|openai|huggingface|ollama]
# Installs or updates the services. Safe to run again:
# your settings, actions and strings are kept, replaced workflows are backed up.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/app"
DEST="$HOME/.config/llm-automator"
SERVICES="$HOME/Library/Services"
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

PROVIDER="${1:-}"
SETTINGS="$DEST/settings.toml"
[ -e "$SETTINGS" ] || SETTINGS="$SRC/settings.toml"
if [ -n "$PROVIDER" ] && ! grep -qxF "[providers.$PROVIDER]" "$SETTINGS"; then
  echo "Unknown provider: $PROVIDER. Choose one of:"
  sed -n 's/^\[providers\.\(.*\)\]$/  \1/p' "$SETTINGS"
  exit 1
fi

if ! command -v uv >/dev/null; then
  echo "uv is required. Install it with 'brew install uv', then run this again."
  echo "Other ways: https://docs.astral.sh/uv/getting-started/installation/"
  exit 1
fi

mkdir -p "$DEST" "$SERVICES"
cp "$SRC/llm_automator.py" "$SRC/run.sh" "$DEST/"
chmod +x "$DEST/run.sh"
FIRST_TIME=yes
[ -e "$DEST/settings.toml" ] && FIRST_TIME=no
for f in settings.toml actions.toml strings.toml; do
  if [ -e "$DEST/$f" ]; then echo "Kept your $f"; else cp "$SRC/$f" "$DEST/"; fi
done

for name in llm-automator llm-automator-menu; do
  new="$ROOT/$name.workflow"; old="$SERVICES/$name.workflow"
  if [ -e "$old" ]; then
    diff -rq -x QuickLook -x .DS_Store "$new" "$old" >/dev/null && continue
    backup="$DEST/backup/$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$backup"
    mv "$old" "$backup/"
    echo "Backed up $name.workflow to $backup"
  fi
  cp -R "$new" "$SERVICES/"
done
/System/Library/CoreServices/pbs -update || true

if [ -n "$PROVIDER" ]; then
  "$DEST/run.sh" setup "$PROVIDER"
elif [ "$FIRST_TIME" = yes ] && [ -t 0 ]; then
  "$DEST/run.sh" setup
fi
"$DEST/run.sh" doctor
