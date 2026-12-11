#!/bin/bash
#
# Omarchy macOS Keys Uninstaller
# Removes macOS-style bindings (marker-based, non-destructive)
#

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print functions
print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Omarchy macOS Keys Uninstaller${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Remove keyd marker sections
restore_keyd() {
    print_info "Removing keyd macOS sections..."
    
    local keyd_conf="/etc/keyd/default.conf"
    
    if [[ -f "$keyd_conf" ]] && grep -q "# MACOS_META_START" "$keyd_conf"; then
        sudo sed -i '/# MACOS_META_START/,/# MACOS_META_END/d' "$keyd_conf"
        sudo sed -i -e :a -e '/^\n*$/{$d;N;ba;}' "$keyd_conf"
        print_success "Removed macOS meta sections from $keyd_conf"
    else
        print_info "No macOS keyd config found, skipping"
    fi
    
    if sudo keyd reload &>/dev/null; then
        print_success "keyd reloaded"
    fi
}

# Remove Hyprland marker sections and files
restore_hyprland() {
    print_info "Removing Hyprland macOS configuration..."
    
    # Remove Lua bindings file
    if [[ -f ~/.config/hypr/macos-bindings.lua ]]; then
        rm -f ~/.config/hypr/macos-bindings.lua
        print_success "Removed macos-bindings.lua"
    fi
    
    # Remove require() from hyprland.lua
    local hyprland_lua="$HOME/.config/hypr/hyprland.lua"
    if [[ -f "$hyprland_lua" ]] && grep -qF -- "-- MACOS_HYPR_START" "$hyprland_lua"; then
        sed -i '/-- MACOS_HYPR_START/,/-- MACOS_HYPR_END/d' "$hyprland_lua"
        sed -i -e :a -e '/^\n*$/{$d;N;ba;}' "$hyprland_lua"
        print_success "Removed require() from hyprland.lua"
    fi
    
    # Remove helper script
    if [[ -f ~/.local/bin/close-window.sh ]]; then
        rm -f ~/.local/bin/close-window.sh
        print_success "Removed ~/.local/bin/close-window.sh"
    fi
}

# Reload services
reload_services() {
    print_info "Reloading services..."
    
    if hyprctl reload &>/dev/null; then
        print_success "Hyprland configuration reloaded"
    else
        print_warning "Could not reload Hyprland automatically"
    fi
}

# Print summary
print_summary() {
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Uninstallation Complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo "macOS-style bindings removed. Defaults restored."
    echo ""
    echo "To reinstall: ./install.sh"
    echo ""
}

# Confirmation prompt
confirm_uninstall() {
    print_header
    
    echo -e "${YELLOW}This will remove:${NC}"
    echo "  - macOS keyd remapping (Super → Ctrl)"
    echo "  - macOS Hyprland bindings (Super+Q, Alt+T/F/O/S, etc.)"
    echo "  - close-window.sh helper script"
    echo ""
    read -p "Continue? (y/N) " -n 1 -r
    echo ""
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Uninstall cancelled"
        exit 0
    fi
}

# Main uninstall flow
main() {
    confirm_uninstall
    
    restore_keyd
    restore_hyprland
    reload_services
    print_summary
}

# Run main function
main "$@"
