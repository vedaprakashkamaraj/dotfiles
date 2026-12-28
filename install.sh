#!/usr/bin/env bash
# Link the dotfiles in this repo into $HOME.
# Run from anywhere: bash ~/dotfiles/install.sh
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"

DIRS=(
  ".config/hypr"
  ".config/foot"
  ".config/alacritty"
  ".config/ghostty"
  ".config/btop"
  ".config/lazygit"
  ".config/git"
  ".config/omarchy/branding"
  ".config/omarchy/defaults"
  ".config/omarchy/extensions"
  ".config/omarchy/hooks"
  ".config/omarchy/icons"
  ".config/omarchy/themed"
  ".config/omarchy/plugins/veda.desktop-pins"
  ".config/omarchy/plugins/veda.groove"
  ".config/omarchy/plugins/veda.xconnect"
  ".config/omarchy/themes/vedaprakash"
  ".config/omarchy/themes/marvels-spider-man-playstation-4-playstation-5-pc-games-3840x216"
  ".config/omarchy/themes/whatsapp-image-2026-12-09-at-12-40-43-pm"
)

FILES=(
  ".bashrc"
  ".bash_profile"
  ".config/starship.toml"
  ".config/omarchy/shell.json"
  ".config/omarchy/shell.toml"
)

link() {
  local rel="$1"
  local src="$HOME_DIR/$rel"
  local dest="$REPO/$rel"

  if [ ! -e "$dest" ]; then
    echo "missing in repo (skipping): $rel"
    return 0
  fi
  if [ -L "$src" ]; then
    if [ "$(readlink -f "$src")" = "$(readlink -f "$dest")" ]; then
      echo "ok: $rel"
    else
      echo "warning: $rel is a symlink to $(readlink "$src") (left alone)"
    fi
    return 0
  fi
  if [ -e "$src" ]; then
    local backup="$src.bak.$(date +%s)"
    mv "$src" "$backup"
    echo "backed up existing: $backup"
  fi
  mkdir -p "$(dirname "$src")"
  ln -s "$dest" "$src"
  echo "linked: $rel -> $dest"
}

for rel in "${DIRS[@]}" "${FILES[@]}"; do
  link "$rel"
done
