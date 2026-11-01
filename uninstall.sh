#!/usr/bin/env bash
# Removes the cd-picker source line from ~/.zshrc. Leaves fzf and this checkout in place.
set -euo pipefail

ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
MARKER="# cd-picker"

if [ -f "$ZSHRC" ] && grep -qF "$MARKER" "$ZSHRC"; then
  tmp="$(mktemp)"
  awk -v marker="$MARKER" '
    $0 == marker { skip = 1; next }
    skip { skip = 0; next }
    { print }
  ' "$ZSHRC" > "$tmp" && cat "$tmp" > "$ZSHRC" && rm -f "$tmp"
  echo "Removed cd-picker from $ZSHRC. Open a new terminal to finish."
else
  echo "cd-picker isn't in $ZSHRC; nothing to do."
fi
