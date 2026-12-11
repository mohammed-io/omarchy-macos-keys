#!/bin/bash
#
# Omarchy macOS Keys Installer
# Transforms Omarchy/Hyprland keyboard shortcuts to macOS style
#

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/config"

# Print functions
print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Omarchy macOS Keys Installer${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Error handler
error_exit() {
    print_error "$1"
    exit 1
}

# Check if running on Omarchy
check_omarchy() {
    if [[ ! -d "$HOME/.local/share/omarchy" ]]; then
        print_warning "Omarchy not detected in standard location"
        read -p "Continue anyway? (y/N) " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 0
        fi
    fi
}

# Install keyd using pacman
install_keyd_package() {
    print_info "Installing keyd..."
    if sudo pacman -S --noconfirm keyd; then
        print_success "keyd installed successfully"
        return 0
    else
        print_error "Failed to install keyd"
        return 1
    fi
}

# Check prerequisites
check_prerequisites() {
    print_info "Checking prerequisites..."
    
    # Check for sudo access
    if ! sudo -n true 2>/dev/null; then
        print_warning "This script requires sudo access for keyd configuration"
        sudo -v || error_exit "Sudo access required"
    fi
    
    # Check for keyd
    if ! command -v keyd &>/dev/null; then
        print_warning "keyd is not installed"
        echo ""
        echo "keyd is required for system-level key remapping."
        read -p "Would you like to install it now? (Y/n) " -n 1 -r
        echo ""
        
        if [[ $REPLY =~ ^[Nn]$ ]]; then
            print_info "Installation cancelled"
            print_info "To install manually, run: sudo pacman -S keyd"
            exit 0
        fi
        
        if ! install_keyd_package; then
            error_exit "keyd installation failed. Please install manually: sudo pacman -S keyd"
        fi
    fi
    
    # Verify keyd is working
    if ! keyd --version &>/dev/null; then
        error_exit "keyd appears to be installed but not working properly"
    fi
    
    # Check Hyprland is running
    if ! pgrep -x Hyprland &>/dev/null; then
        print_warning "Hyprland not currently running"
    fi
    
    print_success "Prerequisites check complete"
}

# Install keyd configuration (marker-based, non-destructive)
install_keyd() {
    print_info "Installing keyd configuration..."
    
    local keyd_conf="/etc/keyd/default.conf"
    local start_marker="# MACOS_META_START"
    local end_marker="# MACOS_META_END"
    
    # Check if already fully installed (markers + required sections)
    if [[ -f "$keyd_conf" ]] && grep -q "$start_marker" "$keyd_conf" && \
       grep -q '^\[ids\]' "$keyd_conf" && grep -q '^\[main\]' "$keyd_conf"; then
        print_info "macOS keyd config already present, skipping"
        return 0
    fi
    
    # Create /etc/keyd/ if needed
    if [[ ! -d /etc/keyd ]]; then
        sudo mkdir -p /etc/keyd
    fi
    
    # Create empty config if none exists
    if [[ ! -f "$keyd_conf" ]]; then
        sudo touch "$keyd_conf"
        print_info "Created empty $keyd_conf"
    fi
    
    # Add [ids] and [main] if missing (prepend if needed)
    if ! grep -q '^\[ids\]' "$keyd_conf" || ! grep -q '^\[main\]' "$keyd_conf"; then
        local preamble=""
        grep -q '^\[ids\]' "$keyd_conf" || preamble+="[ids]\n*\n\n"
        grep -q '^\[main\]' "$keyd_conf" || preamble+="[main]\n# Base layer - no changes\n\n"
        local tmpfile
        tmpfile=$(mktemp)
        printf "$preamble" > "$tmpfile"
        cat "$keyd_conf" >> "$tmpfile"
        sudo mv "$tmpfile" "$keyd_conf"
    fi
    
    # Append our marker-wrapped sections
    cat "$CONFIG_DIR/keyd/macos-meta.conf" | sudo tee -a "$keyd_conf" > /dev/null
    print_success "Appended macOS meta sections to $keyd_conf"
    
    # Validate keyd config
    if sudo keyd reload 2>/dev/null || sudo systemctl restart keyd; then
        print_success "keyd configuration validated and active"
    else
        print_error "keyd configuration failed to load"
        print_info "Removing macOS sections..."
        sudo sed -i "/$start_marker/,/$end_marker/d" "$keyd_conf"
        error_exit "Installation failed - keyd config invalid"
    fi
    
    # Enable keyd service
    sudo systemctl enable keyd &>/dev/null || true
    print_success "keyd service enabled"
}

# Install Hyprland configuration
install_hyprland() {
    print_info "Installing Hyprland configuration..."
    
    # Install graceful-close helper script
    mkdir -p ~/.local/bin
    cp "$SCRIPT_DIR/close-window.sh" ~/.local/bin/close-window.sh
    chmod +x ~/.local/bin/close-window.sh
    print_success "Installed ~/.local/bin/close-window.sh"
    
    # Install macOS bindings Lua config
    cp "$CONFIG_DIR/hypr/macos-bindings.lua" ~/.config/hypr/macos-bindings.lua
    print_success "Installed macos-bindings.lua"
    
    # Add require() to hyprland.lua with markers (if not present)
    local hyprland_lua="$HOME/.config/hypr/hyprland.lua"
    local start_marker="-- MACOS_HYPR_START"
    local end_marker="-- MACOS_HYPR_END"
    
    if [[ -f "$hyprland_lua" ]] && ! grep -qF -- "$start_marker" "$hyprland_lua"; then
        echo "" >> "$hyprland_lua"
        echo "$start_marker" >> "$hyprland_lua"
        echo 'require("hypr.macos-bindings")' >> "$hyprland_lua"
        echo "$end_marker" >> "$hyprland_lua"
        print_success "Added require() to hyprland.lua"
    fi
    
    # Reload Hyprland configuration
    if hyprctl reload &>/dev/null; then
        print_success "Hyprland configuration reloaded"
    else
        print_warning "Could not reload Hyprland automatically"
        print_info "Please reload manually or log out/in"
    fi
}

# Print final summary
print_summary() {
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Installation Complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo "Key mappings active:"
    echo "  Super+T       → Ctrl+T  (New tab in apps)"
    echo "  Super+W       → Ctrl+W  (Close tab in apps)"
    echo "  Super+Q       → Quit application gracefully (SIGTERM)"
    echo "  Super+Tab     → Alt+Tab (App switching)"
    echo "  Super+Left    → Home (beginning of line)"
    echo "  Super+Right   → End (end of line)"
    echo ""
    echo "Window management (moved to Alt):"
    echo "  Alt+T         → Toggle floating/tiling"
    echo "  Alt+W         → Close window"
    echo "  Alt+F         → Fullscreen"
    echo "  Alt+O         → Pop window out"
    echo "  Alt+S         → Toggle scratchpad"
    echo ""
    echo "Screenshots:"
    echo "  Super+Shift+3 → Screenshot full screen"
    echo "  Super+Shift+4 → Screenshot selection"
    echo "  Super+Shift+5 → Screenshot options"
    echo ""
    echo "To uninstall: ./uninstall.sh"
    echo ""
}

# Main installation flow
main() {
    print_header
    
    check_omarchy
    check_prerequisites
    install_keyd
    install_hyprland
    print_summary
}

# Run main function
main "$@"
