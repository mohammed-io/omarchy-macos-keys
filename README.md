# Omarchy macOS Keys 🍎

**Make your Omarchy computer work like a Mac.**

This tool changes your keyboard shortcuts so they match macOS. If you're coming from a Mac, this will feel familiar.

## What This Does

| Before (Linux style) | After (macOS style) |
|---------------------|---------------------|
| `Ctrl+T` for new tab | `Super+T` for new tab |
| `Ctrl+W` to close tab | `Super+W` to close tab |
| `Alt+Tab` to switch windows | `Super+Tab` to switch apps |
| `Super` for window management | `Alt` for window management |

**Your Windows/Super key (⊞) becomes the Command key (⌘)**

## Quick Start

1. **Open a terminal**
2. **Run the installer:**
   ```bash
   cd ~/omarchy-macos-keys
   ./install.sh
   ```
3. **Log out and back in** (or restart)
4. **Done!** Try `Super+T` in your browser

### What Gets Installed

The installer will:
- ✅ Install `keyd` (if not already installed) - the tool that remaps keys
- ✅ Backup all your current settings (safe to undo)
- ✅ Enable macOS-style shortcuts
- ✅ Move window management to the `Alt` key

That's it! No other changes to your system.

---

## The Complete Cheat Sheet

### 🎯 Most Important Shortcuts

| To do this... | Press this... |
|--------------|---------------|
| New tab (browser, editor) | `Super + T` |
| Close tab | `Super + W` |
| Quit app | `Super + Q` |
| Copy | `Super + C` *(unchanged)* |
| Paste | `Super + V` *(unchanged)* |
| Switch apps | `Super + Tab` |
| Find | `Super + F` |
| Save | `Super + S` |
| Jump to beginning of line | `Super + Left` |
| Jump to end of line | `Super + Right` |
| Select to beginning of line | `Super + Shift + Left` |
| Select to end of line | `Super + Shift + Right` |
| Jump one word left / right | `Alt + Left` / `Alt + Right` |
| Select one word left / right | `Alt + Shift + Left` / `Alt + Shift + Right` |

### 🪟 Window Management (Now on `Alt`)

These moved from `Super` to `Alt` to avoid conflicts:

| Action | New Key |
|--------|---------|
| Close window | `Alt + W` *(was `Super+W`)* |
| Fullscreen | `Alt + F` *(was `Super+F`)* |
| Toggle floating | `Alt + T` *(was `Super+T`)* |
| Pop out window | `Alt + O` *(was `Super+O`)* |
| Scratchpad | `Alt + S` *(was `Super+S`)* |

### 📸 Screenshots (macOS Style)

| Shortcut | Result |
|----------|--------|
| `Super + Shift + 3` | Screenshot entire screen |
| `Super + Shift + 4` | Screenshot selected area |
| `Super + Shift + 5` | Screenshot menu |

### 🖥️ Workspaces (Unchanged)

| Shortcut | Result |
|----------|--------|
| `Super + 1-0` | Switch to workspace 1-10 |
| `Super + Shift + 1-0` | Move window to workspace 1-10 |

---

## What Changes on My System?

### Files Modified

Only **3 files** are touched:

1. `~/.config/keyd/default.conf` - Your personal keyd configuration (the "real" file)
2. `/etc/keyd/default.conf` - A **symlink** pointing to your user config
3. `~/.config/hypr/macos-bindings.conf` - New file with window management on `Alt`
4. `~/.config/hypr/hyprland.conf` - One line added to load the new bindings

**Why a symlink?** keyd requires its config in `/etc/keyd/`, but we keep the actual file in your home directory where it's safe from system updates and easy to edit.

### Backups Created

Every original file is backed up to:
```
~/omarchy-macos-keys/backup/YYYYMMDD_HHMMSS/
```

These backups are kept forever unless you delete them.

---

## How to Undo (Uninstall)

Changed your mind? No problem:

```bash
cd ~/omarchy-macos-keys
./uninstall.sh
```

This restores **exactly** what you had before. Then log out and back in.

---

## Troubleshooting

### "Shortcuts don't work!"

**Try logging out and back in first.** This is required for keyd to start working.

### "Nothing happens when I press Super+T"

1. Check if keyd is running:
   ```bash
   sudo systemctl status keyd
   ```
2. If it's not running, try:
   ```bash
   sudo systemctl enable --now keyd
   ```
3. Reload Hyprland:
   ```bash
   hyprctl reload
   ```

### "Some apps don't respond to Super+ shortcuts"

Some apps (like games) grab the keyboard directly. This is normal - they bypass the system remapping.

### "I want to change something"

Edit the files directly:
- **Key remapping**: `/etc/keyd/default.conf`
- **Window shortcuts**: `~/.config/hypr/macos-bindings.conf`

Then reload:
```bash
sudo keyd reload
hyprctl reload
```

---

## For Advanced Users

### How It Works

1. **keyd** runs at the system level (below Hyprland) and converts `Super+Key` to `Ctrl+Key` before applications see it
2. **Hyprland** bindings that conflicted are moved from `Super` to `Alt`
3. **Copy/Paste** remain handled by Hyprland's existing `clipboard.conf` (uses `Ctrl+Insert` which is more compatible)

### Terminal Configuration

Your terminal keeps its default shortcuts. If you want `Super+T` to open new tabs:

- **Ghostty**: Add to `~/.config/ghostty/config`:
  ```
  keybind = ctrl+t=new_tab
  ```
- **Kitty**: Add to `~/.config/kitty/kitty.conf`:
  ```
  map ctrl+t new_tab
  ```
- **Alacritty**: Add to `~/.config/alacritty/alacritty.toml`:
  ```toml
  [[keyboard.bindings]]
  key = "T"
  mods = "Control"
  action = "SpawnNextTab"
  ```

---

## File Structure

```
omarchy-macos-keys/
├── install.sh              # Run this to install
├── uninstall.sh            # Run this to remove
├── README.md               # This file
├── config/
│   ├── keyd/
│   │   └── default.conf    # Key remapping rules
│   └── hypr/
│       └── macos-bindings.conf  # Window management rules
└── backup/                 # Your original configs (auto-created)
    └── 20240302_120000/
        ├── keyd-default.conf.backup
        ├── hyprland.conf.backup
        └── bindings.conf.backup
```

---

## Credits

- **keyd** - The magic that makes key remapping work
- **Omarchy** - The Linux distribution
- **Hyprland** - The window manager

## License

MIT License - Use it, change it, share it.
