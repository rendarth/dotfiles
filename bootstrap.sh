#!/usr/bin/env bash
# bootstrap.sh — symlink dotfiles into ~/.config safely (backs up existing non-symlinks).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$CONFIG_DIR"

link_item() {
  local src="$1"
  local dst="$2"

  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    return 0
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "${dst}.bak.$(date +%s)"
  fi

  ln -s "$src" "$dst"
}

for item in mango dms alacritty fish starship.toml; do
  link_item "$REPO/.config/$item" "$CONFIG_DIR/$item"
done

# DMS compatibility symlink
if [ ! -e "$CONFIG_DIR/DankMaterialShell" ] && [ ! -L "$CONFIG_DIR/DankMaterialShell" ]; then
  ln -s dms "$CONFIG_DIR/DankMaterialShell"
fi
