# Omarchy macOS Keys 🍎

macOS-style shortcuts on Omarchy (Arch + Hyprland), so a Mac and a Linux desktop share one muscle memory. **Super behaves like ⌘** and window management moves to **Alt**.

## Why

I use a Mac and an Omarchy desktop every day, and I got tired of keeping two sets of muscle memory. So I made Omarchy follow the Mac instead: Super is ⌘, window management sits on Alt, and the arrow keys navigate text the way macOS does.

## Install

```bash
git clone https://github.com/mohammed-io/omarchy-macos-keys.git ~/omarchy-macos-keys
cd ~/omarchy-macos-keys
./install.sh
```

Needs Omarchy, `keyd` (installed with pacman if missing), `jq` and `sudo`. It adds a marker block to `/etc/keyd/default.conf`, installs `~/.local/bin/close-window.sh` and `~/.config/hypr/macos-bindings.lua`, requires the latter from `hyprland.lua`, then reloads keyd and Hyprland. Safe to re-run; update with `git pull && ./install.sh`.

If nothing changes, run `sudo keyd reload` or log out and back in. Check Hyprland with `hyprctl configerrors`.

## Keys

`Super` = ⌘, `Alt` = Option.

**Apps** - keyd sends the `Ctrl` chord: `Super + T/W/N/O/S/F/Z/Y/A/P/R/L/K/U/D/G`, `Equal`, `Minus` act as the same key with `Ctrl` (`Shift` variants too: `T W N S Z Equal Minus`).

**Text** - `Super + ←/→` line start/end · `Super + Shift + ←/→` select to line start/end · `Super + Alt + ←/→` document start/end · `Alt + ←/→` word left/right · `Alt + Shift + ←/→` select by word.

**Windows** - `Alt + T` float · `Alt + F` fullscreen · `Alt + Ctrl + F` tiled fullscreen · `Alt + O` pop out · `Alt + S` scratchpad · `Alt + J` split · `Super + Q` quit · `Super + M` minimize · `Super + Tab` next window.

**Screenshots** - `Super + Shift + 3/4/5` full / region / options.

**Workspaces** - `Super + 1-0`, `Super + Shift + 1-0`.

`Super + C/V/X` are not remapped (copy/paste/cut stay on `Ctrl`). keyd runs below Hyprland, so `Super + H`, `Super + Ctrl + H` and `Super + Shift + 3/4/5` are shadowed by keyd's remaps.

## Caps Lock as Escape

Optional: `./toggle-caps-escape.sh [enable|disable|status]`.

## Uninstall

```bash
./toggle-caps-escape.sh disable   # only if you enabled Caps Lock as Escape
./uninstall.sh
```

This removes everything the installer added (the keyd marker block, the Lua file, its `require()` and `close-window.sh`) and reloads. Log out and back in afterwards.

## License

MIT - use it, change it, share it.
