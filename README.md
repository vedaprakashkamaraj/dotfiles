# Dotfiles

Omarchy and home configuration for `@vedaprakashkamaraj`, symlinked into `$HOME`.

## Included

- `~/.config/hypr` — Hyprland config
- `~/.config/omarchy` — shell (`shell.json`, `shell.toml`), bar/dock/menu extensions, custom hooks, branding, defaults, icons, user plugins (`veda.*`) and custom themes
- `~/.config/foot`, `~/.config/alacritty`, `~/.config/ghostty` — terminals
- `~/.config/btop`, `~/.config/lazygit` — CLI tools
- `~/.config/git/config`, `~/.config/starship.toml` — git and prompt
- `~/.bashrc`, `~/.bash_profile` — shell startup

Upstream plugins/themes cloned by `omarchy plugin` / `omarchy theme` live in `~/.config/omarchy/` directly and are intentionally **not** tracked here (their `.git` histories are managed by Omarchy). Secrets (SSH keys, tokens, browser profiles) are never tracked.

## Apply on a new machine

```bash
git clone <this-repo> ~/dotfiles
bash ~/dotfiles/install.sh
```

The script skips anything already linked correctly and backs up any conflicting file before creating a symlink.

## Notes

- Editing a config in `~/.config` edits the file in this repo directly (symlink), so commit from `~/dotfiles`.
- `omarchy refresh` replaces configs with copies from `/usr/share/omarchy`; after a refresh, re-run `install.sh` to restore symlinks.
