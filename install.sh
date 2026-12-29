#!/usr/bin/env bash
# Install dotfiles from this repository into $HOME.
#
# Usage:
#   ./install.sh            # Symlink repo files into $HOME (default)
#   ./install.sh --copy     # Copy files into $HOME instead of symlinking
#
# Existing files at destination paths are backed up to <file>.bak.<timestamp>
# before being replaced. Safe to run multiple times.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="symlink"

case "${1:-}" in
    ""|--symlink) MODE="symlink" ;;
    --copy)       MODE="copy" ;;
    -h|--help)
        sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
        exit 0
        ;;
    *)
        echo "Unknown option: $1" >&2
        echo "Usage: $0 [--copy | --symlink]" >&2
        exit 1
        ;;
esac

STAMP="$(date +%Y%m%d%H%M%S)"

should_skip() {
    case "$1" in
        install.sh|README.md|.gitignore) return 0 ;;
        *) return 1 ;;
    esac
}

count=0
while IFS= read -r -d '' src; do
    rel="${src#"$REPO_DIR"/}"
    if should_skip "$rel"; then
        continue
    fi

    dest="$HOME/$rel"
    mkdir -p "$(dirname "$dest")"

    # Already linked to this exact repo file
    if [[ "$MODE" == "symlink" && -L "$dest" && "$(readlink -f "$dest")" == "$src" ]]; then
        echo "OK      $rel (already linked)"
        continue
    fi

    if [[ -e "$dest" || -L "$dest" ]]; then
        backup="${dest}.bak.${STAMP}"
        mv "$dest" "$backup"
        echo "Backup  $rel -> ${rel}.bak.${STAMP}"
    fi

    if [[ "$MODE" == "symlink" ]]; then
        ln -s "$src" "$dest"
        echo "Link    $rel"
    else
        cp -a "$src" "$dest"
        echo "Copy    $rel"
    fi
    count=$((count + 1))
done < <(find "$REPO_DIR" -type f -not -path "$REPO_DIR/.git/*" -print0)

echo
echo "Done: $count file(s) installed in $MODE mode."
