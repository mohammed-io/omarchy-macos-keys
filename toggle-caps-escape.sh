#!/bin/bash
#
# Toggle Caps Lock as Escape
# Appends/removes capslock = esc markers in keyd configuration
#

set -euo pipefail

KEYD_CONF="/etc/keyd/default.conf"
START_MARKER="# CAPSLOCK_ESCAPE_START"
END_MARKER="# CAPSLOCK_ESCAPE_END"

is_enabled() {
    [[ -f "$KEYD_CONF" ]] && grep -q "$START_MARKER" "$KEYD_CONF"
}

enable_caps_escape() {
    if is_enabled; then
        echo "Caps Lock as Escape is already enabled"
        return 0
    fi

    if [[ ! -f "$KEYD_CONF" ]]; then
        echo "Error: $KEYD_CONF not found"
        echo "Run install.sh first"
        exit 1
    fi

    # Check if [main] exists — insert before next section
    local line
    line=$(awk '/^\[main\]/{ found=1; next } found && /^\[/{ print NR; exit }' "$KEYD_CONF")

    if [[ -n "$line" ]]; then
        # Insert before next [section]
        sudo sed -i "${line}i# CAPSLOCK_ESCAPE_START\n# Caps Lock acts as additional Escape key\ncapslock = esc\n# CAPSLOCK_ESCAPE_END" "$KEYD_CONF"
    else
        # No [main] found — append at end
        printf '\n# CAPSLOCK_ESCAPE_START\n# Caps Lock acts as additional Escape key\ncapslock = esc\n# CAPSLOCK_ESCAPE_END\n' | sudo tee -a "$KEYD_CONF" > /dev/null
    fi

    echo "✓ Caps Lock as Escape enabled"
}

disable_caps_escape() {
    if ! is_enabled; then
        echo "Caps Lock as Escape is already disabled"
        return 0
    fi

    sudo sed -i "/$START_MARKER/,/$END_MARKER/d" "$KEYD_CONF"
    sudo sed -i -e :a -e '/^\n*$/{$d;N;ba;}' "$KEYD_CONF"
    echo "✓ Caps Lock as Escape disabled"
}

show_status() {
    if is_enabled; then
        echo "Status: Caps Lock as Escape is ENABLED"
    else
        echo "Status: Caps Lock as Escape is DISABLED"
    fi
}

usage() {
    echo "Usage: $0 [enable|disable|status]"
    echo ""
    echo "Commands:"
    echo "  enable   - Enable Caps Lock as Escape"
    echo "  disable  - Disable Caps Lock as Escape"
    echo "  status   - Show current status"
    echo ""
    echo "If no command provided, toggles current state"
}

case "${1:-}" in
    enable)  enable_caps_escape ;;
    disable) disable_caps_escape ;;
    status)  show_status; exit 0 ;;
    -h|--help|help) usage; exit 0 ;;
    "")
        if is_enabled; then
            disable_caps_escape
        else
            enable_caps_escape
        fi
        ;;
    *)
        echo "Unknown command: $1"
        usage
        exit 1
        ;;
esac

if sudo -n true 2>/dev/null; then
    sudo keyd reload
    echo "✓ keyd reloaded"
else
    echo ""
    echo "⚠ Run 'sudo keyd reload' to apply changes"
fi
