# Dotfiles — Fedora Sway (`fedora-sway` branch)

> **Branch note:** This repo's `main` branch holds the **Omarchy / Hyprland** dotfiles.
> You are viewing **`fedora-sway`**, which holds the **Fedora 44 Sway** dotfiles (Tokyo Night).

Personal Linux dotfiles from a **Fedora 44 Sway** setup using the **Tokyo Night** color palette.

## What's inside

| Path in `$HOME` | Description |
|---|---|
| `.bashrc`, `.bash_profile`, `.bash_logout` | Shell startup files |
| `.config/sway/` | Sway window manager config (`config` + `config.d/10-outputs.conf` saved display layout) |
| `.config/waybar/` | Waybar status bar config (`config.jsonc`, `style.css`, `power_menu.xml`) |
| `.config/rofi/` | Rofi launcher theme (Tokyo Night) |
| `.config/kitty/`, `.config/foot/` | Terminal configs (Kitty Tokyo Night + Foot) |
| `.config/starship.toml` | Starship prompt config |
| `.config/fastfetch/` | Fastfetch system info config |
| `.config/nvim/` | Neovim config (`init.lua` + `lazy-lock.json`) |
| `.config/yazi/` | Yazi file manager theme and config |
| `.config/swaylock/` | Swaylock screen locker config |
| `.config/gtk-3.0/`, `.config/gtk-4.0/` | GTK theme settings and CSS |
| `.config/environment.d/` | Session environment variables (`90-dark.conf`) |
| `.config/user-dirs.dirs` | XDG user directory settings |
| `.config/opencode/cli.json` | OpenCode CLI theme |
| `.local/bin/display-menu` | Custom Sway display settings menu (bound to `Super+Shift+D`) |
| `.local/bin/set-wallpaper` | Rofi wallpaper picker (`Super+Shift+W`) |
| `.local/bin/kitty` | Kitty wrapper script forcing software EGL (`LIBGL_ALWAYS_SOFTWARE=1`) |
| `.local/share/applications/` | Custom `.desktop` launcher entries |

## Install on a new machine

```bash
git clone -b fedora-sway https://github.com/vedaprakashkamaraj/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

By default `install.sh` **symlinks** files from `~/dotfiles` into your `$HOME`, so edits in `~/.config/...` are automatically tracked by this repo.

Options:
- `./install.sh --copy` — copy files instead of symlinking
- Existing files are never deleted — they are moved to `<file>.bak.<timestamp>` first.
- Safe to re-run; it is idempotent.

## Daily usage (with symlinks)

Since files in `$HOME` point to `~/dotfiles`, you can edit configs normally and push updates:

```bash
cd ~/dotfiles
git add -A
git commit -m "Update configs"
git push
```

## Intentionally NOT tracked

To keep this public repo clean and safe, the following are **not** included:
- Secrets, keyrings, tokens (`~/.local/share/keyrings`, `service.json`, etc.)
- Browser profiles and cookies (`.mozilla`, `.config/mozilla`)
- Shell history, caches, logs (`.bash_history`, `.cache`, `.local/state`)
- Downloaded binaries (`yazi`, `starship`, `kitty`, `wdisplays` binaries in `~/.local/bin`, `~/.opencode`)

Install tools on Fedora instead, e.g.:
```bash
sudo dnf install sway waybar rofi kitty foot starship fastfetch neovim yazi kanshi wlr-randr brightnessctl wdisplays
```

## Notes

- **Wallpaper:** `.config/sway/config` points to `/home/veda/Downloads/1353829.png` — change it or run `Super+Shift+W` (`~/.local/bin/set-wallpaper`) on a new machine.
- **Paths:** Some scripts and `.desktop` files use `/home/veda/...` — update them if your username is different.
- **Display settings GUI (`wdisplays`):** `~/.local/bin/display-menu` opens `wdisplays` if installed, and can install/save layouts on its own. Settings persist in `~/.config/sway/config.d/10-outputs.conf`.
