-- ============================================================================
-- macOS-Style Window Management Bindings for Omarchy/Hyprland
-- ============================================================================
-- Remaps window management from SUPER to ALT to avoid conflicts
-- with macOS-style app shortcuts (handled by keyd at system level)
--
-- Installation: require("hypr.macos-bindings") in hyprland.lua
-- ============================================================================

-- Unbind SUPER defaults (moved to ALT)
hl.unbind("SUPER + T")
hl.unbind("SUPER + W")
hl.unbind("SUPER + F")
hl.unbind("SUPER + O")
hl.unbind("SUPER + S")
hl.unbind("SUPER + TAB")
hl.unbind("SUPER + SHIFT + TAB")
hl.unbind("SUPER + CTRL + TAB")
hl.unbind("SUPER + CTRL + H")

-- Close window with SUPER+Q (macOS-style graceful close via SIGTERM)
o.bind("SUPER + Q", "Close window (graceful)", "close-window.sh")

-- Window management (moved to ALT)
o.bind("ALT + T", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }))
o.bind("ALT + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
o.bind("ALT + O", "Pop window out (float & pin)", "omarchy-hyprland-window-pop")
o.bind("ALT + S", "Toggle scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
o.bind("ALT + CTRL + F", "Tiled full screen", "omarchy-hyprland-window-tiled-fullscreen-toggle")
o.bind("ALT + J", "Toggle window split", hl.dsp.layout("togglesplit"))

-- macOS-style app controls (SUPER)
o.bind("SUPER + H", "Hide window (minimize)", "hyprctl dispatch movetoworkspacesilent special:minimized")
o.bind("SUPER + M", "Minimize window", "hyprctl dispatch movetoworkspacesilent special:minimized")
o.bind("SUPER + CTRL + H", "Unhide window", hl.dsp.workspace.toggle_special("minimized"))

-- macOS-style word jump (ALT+Left/Right = Option+Left/Right on macOS)
-- Linux apps use CTRL+Left/Right for word-wise motion, so forward that chord
-- to the focused window. Down/up are split to avoid stuck synthetic key state.
local function send_word_jump(mods, key)
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

o.bind("ALT + LEFT", "Word left", function() send_word_jump("CTRL", "LEFT") end)
o.bind("ALT + RIGHT", "Word right", function() send_word_jump("CTRL", "RIGHT") end)
o.bind("ALT + SHIFT + LEFT", "Select word left", function() send_word_jump("CTRL SHIFT", "LEFT") end)
o.bind("ALT + SHIFT + RIGHT", "Select word right", function() send_word_jump("CTRL SHIFT", "RIGHT") end)

-- macOS-style app switching (SUPER+TAB)
o.bind("SUPER + TAB", "Next application", "cyclenext")
o.bind("SUPER + SHIFT + TAB", "Previous application", "cyclenext,prev")

-- macOS-style screenshots (SUPER+SHIFT+3/4/5)
o.bind("SUPER + SHIFT + 3", "Screenshot full screen", "omarchy-cmd-screenshot")
o.bind("SUPER + SHIFT + 4", "Screenshot selection", 'grim -g "$(slurp)" - | wl-copy')
o.bind("SUPER + SHIFT + 5", "Screenshot options", "omarchy-menu capture")
