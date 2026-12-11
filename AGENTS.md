# AGENTS.md

Instructions for coding agents working in this repository. Read this first: it explains what the project is and the rules that keep it safe to install, upgrade and remove.

## What this project is

A small shell-and-config project that installs macOS-style keybindings on Omarchy (Arch Linux + Hyprland). There is no build system: the scripts and config templates are the product.

- Repository: https://github.com/mohammed-io/omarchy-macos-keys (branch `main`)
- Runtime pieces are installed into `/etc/keyd/`, `~/.config/hypr/` and `~/.local/bin/`.

## The rules

Every change must satisfy all five. If a design cannot, stop and explain the trade-off before implementing it.

### 1. Never write to package-owned files

`/usr/share/omarchy/` belongs to the Omarchy package: upgrades overwrite it, so an edit there is either lost or fights the package. Read it freely for defaults and examples, never write to it.

The same goes for anything else owned by pacman. Before editing a file outside this repo, check:

```bash
pacman -Qo /path/to/file   # prints the owning package, or errors if none
```

If a package owns the file, do not edit it. Override it from a user location instead.

### 2. Prefer a separate file over editing a shared one

Work down this list and stop at the first option that works:

| # | Approach | Example |
|---|----------|---------|
| 1 | A new standalone file the program loads on its own | `config/hypr/macos-bindings.lua` → `~/.config/hypr/macos-bindings.lua` |
| 2 | A one-line include/require in a user-owned config, wrapped in markers | `require("hypr.macos-bindings")` in `~/.config/hypr/hyprland.lua` |
| 3 | A marker-delimited block appended to an existing config | the `[meta]` block in `/etc/keyd/default.conf` |
| 4 | Editing a shared file in place | **never** |

If you think you need option 4, stop and ask.

### 3. Every change must be undoable

- `install.sh` and `uninstall.sh` are a pair. Anything install adds, uninstall removes, and nothing else.
- `uninstall.sh` restores the state from before install: it deletes only the marker blocks and files this repo created and leaves the user's own configuration untouched.
- Install is idempotent. Running it twice must not duplicate sections or files.
- Back up a file before its first modification: the timestamped `.bak.*` convention Omarchy already uses, or `backup/`, which is git-ignored. Never force-add `backup/`.
- If a change fails validation, roll it back in the same run (see `install_keyd`). Never leave a half-applied state.
- There is always a documented way back: `./uninstall.sh`, plus `./toggle-caps-escape.sh disable` for the optional Caps Lock change.

### 4. Survive upgrades

Installs must keep working after an Omarchy or keyd upgrade:

- Depend on user-owned locations (`~/.config/...`) and standalone config files, not on internals of `/usr/share/omarchy/`.
- Do not fight defaults, override them. The Lua bindings unbind the Super defaults and rebind them on Alt; new defaults can be handled the same way.
- `~/.config/hypr/hyprland.lua` is user-owned and is not rewritten by Omarchy upgrades, so a marker-wrapped `require()` there is acceptable.
- `/etc/keyd/default.conf` is a package config file: pacman keeps local edits but may drop a `.pacnew`, so prefer a separate `/etc/keyd/<name>.conf` when changing keyd setup. keyd loads every `*.conf` in `/etc/keyd/`, and each file must begin with an `[ids]` section (see `man keyd`).
- After an upgrade, `./install.sh` must still succeed and `./uninstall.sh` must still remove everything.

### 5. Keep it clean

- Do the minimum: no extra files, no dead bindings, no leftover markers, no duplicate config.
- No silent state. If a reload cannot be done automatically, say so and print the exact command the user must run.
- `config/` templates are the source of truth. Live files are machine state and are never committed.
- Keep the README cheat sheet and project layout in sync with the code.

## Layout

| Path | Purpose |
|------|---------|
| `install.sh` | Installs keyd config, Hyprland bindings and helper scripts |
| `uninstall.sh` | Removes everything it installed, using marker comments |
| `close-window.sh` | Graceful close helper (SIGTERM, then SIGKILL after 5s) |
| `toggle-caps-escape.sh` | Adds/removes Caps Lock as Escape in keyd |
| `config/keyd/macos-meta.conf` | keyd layer remapping Super to Ctrl |
| `config/hypr/macos-bindings.lua` | Hyprland bindings (window management on Alt, app switching, screenshots, word jump) |

## Installed pieces

| Repo file | Installed to | Mechanism |
|-----------|--------------|-----------|
| `config/keyd/macos-meta.conf` | `/etc/keyd/default.conf` | marker block `# MACOS_META_START` … `# MACOS_META_END` |
| `config/hypr/macos-bindings.lua` | `~/.config/hypr/macos-bindings.lua` | copied file |
| `install.sh` | `~/.config/hypr/hyprland.lua` | marker block `-- MACOS_HYPR_START` … `-- MACOS_HYPR_END` |
| `close-window.sh` | `~/.local/bin/close-window.sh` | copied file |
| `toggle-caps-escape.sh` | `/etc/keyd/default.conf` | marker block `# CAPSLOCK_ESCAPE_START` … `# CAPSLOCK_ESCAPE_END` |

## Marker protocol

The scripts depend on these exact comments:

- `# MACOS_META_START` / `# MACOS_META_END`
- `# CAPSLOCK_ESCAPE_START` / `# CAPSLOCK_ESCAPE_END`
- `-- MACOS_HYPR_START` / `-- MACOS_HYPR_END`

Rules:

- Never rename, remove or hand-edit a marker.
- One block per marker pair. Install checks for the marker before appending.
- Removal always deletes the whole block, START through END, and tidies trailing blank lines.
- Content between markers comes from `config/`. Edit the template, not the live block.

## Validation

Static checks first, before every commit:

```bash
bash -n install.sh uninstall.sh close-window.sh toggle-caps-escape.sh
```

Live checks, only when the task actually changes the running machine:

```bash
hyprctl reload && hyprctl configerrors   # must be clean
keyd check                              # validate keyd config
sudo keyd reload                        # apply it (root required)
```

- `keyd reload` needs root: `sudo keyd reload` in a terminal, or `pkexec keyd reload` with no terminal. Never leave keyd on an old config without telling the user.
- Running `install.sh`/`uninstall.sh` mutates the machine. Prefer static checks unless the task explicitly asks for an install.

## Before you finish

- [ ] No package-owned file was modified.
- [ ] New behavior lives in its own file where the program allows it.
- [ ] `install.sh` and `uninstall.sh` are still symmetric, and install is idempotent.
- [ ] The change was validated (static checks, plus live checks if applied).
- [ ] README cheat sheet and layout still match.
- [ ] Privacy scan is clean (below).

## Privacy

- Committed files must contain no personal data: no home-directory paths, real email addresses, hostnames, tokens, SSH keys or machine backups.
- Before committing, scan the tree:
  ```bash
  grep -rn -i -E "password|secret|token|api[_-]?key|BEGIN .*PRIVATE|/home/|[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}" --exclude-dir=.git .
  ```
- Use a GitHub noreply address for commit authorship when needed.

## Style

- Bash: `set -euo pipefail`, quote variables, reuse the existing `print_*` helpers in `install.sh`/`uninstall.sh`.
- Lua: follow the Omarchy helpers already used here (`o.bind`, `hl.unbind`, `hl.dsp.*`); see `/usr/share/omarchy/default/hypr/bindings/` for examples.
- Keep changes minimal and consistent with the surrounding code.

## Commit style

Short imperative subject, for example:

```
Add word jump on Alt+Left/Right
```
