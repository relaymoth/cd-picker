#!/usr/bin/env bash
# Installs cd-picker: checks for fzf, then adds a source line for this checkout to ~/.zshrc.
# Safe to run more than once. Run it from wherever you cloned the repo.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN="$REPO_DIR/cd-picker.plugin.zsh"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
MARKER="# cd-picker"
MIN_FZF="0.58.0"

version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" = "$2" ]; }

if ! command -v fzf >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    echo "Installing fzf with Homebrew..."
    brew install fzf
  else
    echo "fzf $MIN_FZF+ is required. Install it (https://github.com/junegunn/fzf) and rerun." >&2
    exit 1
  fi
fi

FZF_VERSION="$(fzf --version | awk '{print $1}')"
if ! version_ge "$FZF_VERSION" "$MIN_FZF"; then
  echo "fzf $FZF_VERSION is too old; cd-picker needs $MIN_FZF+ (try: brew upgrade fzf)." >&2
  exit 1
fi

touch "$ZSHRC"
if grep -qF "$MARKER" "$ZSHRC"; then
  # Already installed: repoint the source line in case the repo moved.
  tmp="$(mktemp)"
  awk -v marker="$MARKER" -v line="source \"$PLUGIN\"" '
    prev == marker { print line; prev = ""; next }
    { print; prev = $0 }
  ' "$ZSHRC" > "$tmp" && cat "$tmp" > "$ZSHRC" && rm -f "$tmp"
  echo "cd-picker already in $ZSHRC; source path refreshed."
else
  printf '\n%s\nsource "%s"\n' "$MARKER" "$PLUGIN" >> "$ZSHRC"
  echo "Added cd-picker to $ZSHRC."
fi

echo "Done. Open a new terminal (or run: exec zsh), then type 'cd' followed by a space."
