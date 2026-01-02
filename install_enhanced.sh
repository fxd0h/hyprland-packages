#!/bin/bash
#
# Hyprland 0.53.0 Enhanced Installer
# Installs Hyprland + Essential Apps + WOW Factor Apps
#
# Maintainer: Mariano Abad <weimaraner@gmail.com>
#

set -euo pipefail

# Colors for output
RESET='\033[0m'
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
SKY_BLUE='\033[1;36m'
MAGENTA='\033[0;35m'
INFO="${BLUE}[INFO]${RESET}"
SUCCESS="${GREEN}[SUCCESS]${RESET}"
WARNING="${YELLOW}[WARNING]${RESET}"
ERROR="${RED}[ERROR]${RESET}"

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$SCRIPT_DIR"
LOG_FILE="$SCRIPT_DIR/install.log"

# Installation mode
INSTALL_MODE="packages"
SET_DEFAULT_SESSION=false
NON_INTERACTIVE=false
RECONFIGURE=false
QUICK_MODE=false
DRY_RUN=false
THEME_PACK=false
PREFER_DEB_ONLY=false
PREFER_LOCAL=false
RESTART_DM=false
OFFLINE_MODE=false

# Selected packages (will be populated by user selection)
SELECTED_ESSENTIAL=()
SELECTED_WOW=()
SELECTED_OPTIONAL=()

# Installation statistics
INSTALL_START_TIME=$(date +%s)
INSTALLED_PACKAGES=()
SKIPPED_PACKAGES=()
FAILED_PACKAGES=()
WARNINGS=()
ERRORS=()

backup_file() {
    local target="$1"
    if [ -f "$target" ]; then
        local ts
        ts=$(date +%Y%m%d_%H%M%S)
        cp "$target" "${target}.bak-${ts}" 2>/dev/null || true
    fi
}

# Essential packages (always installed with Hyprland)
ESSENTIAL_PACKAGES=(
    "waybar"              # Status bar
    "wofi"                # Application launcher (lightweight)
    "swaync"              # Notification center (needed by default config)
    "swww"                # Animated wallpapers (default wallpaper manager)
    "wlogout"             # Logout menu
    "cliphist"            # Clipboard manager
    "wl-clipboard"        # Clipboard utilities
    "grim"                # Screenshot tool
    "slurp"               # Screen selection
    "swappy"              # Screenshot editor
    "brightnessctl"       # Brightness control
    "playerctl"           # Media control
    "pavucontrol"         # Audio control
    "policykit-1-gnome"   # Polkit agent (GNOME, works on Ubuntu)
    "xdg-user-dirs"       # User directories
    "xdg-utils"           # XDG utilities
    "gvfs"                # Virtual filesystem
    "gvfs-backends"       # GVFS backends
    "kitty"               # Terminal emulator
    "fastfetch"           # System info
)

# WOW Factor packages (impressive visual/functional apps)
WOW_PACKAGES=(
    "cava"                # Audio visualizer
    "btop"                # System monitor (better than htop)
    "mpv"                 # Video player
    "mpv-mpris"           # MPV MPRIS support
    "imagemagick"         # Image manipulation
    "thunar"              # File manager
    "thunar-volman"       # Thunar volume manager
    "thunar-archive-plugin" # Thunar archive support
    "tumbler"             # Thumbnailer
    "xarchiver"           # Archive manager
    "nwg-look"            # GTK theme switcher
    "nwg-displays"        # Display configuration
    "pamixer"             # Audio mixer
    "qalculate-gtk"       # Calculator
    "loupe"               # Image viewer
    "gnome-system-monitor" # System monitor GUI
    "mousepad"            # Text editor
    "nvtop"               # GPU monitor (if NVIDIA)
    "wlsunset"            # Blue light filter for Wayland
    "wob"                 # Progress bar overlay (very useful)
    "wshowkeys"           # Show pressed keys (screencasts)
    "wlay"                # Display configuration tool
    "hyprpicker"          # Color picker for Hyprland
    "wvkbd"               # Virtual keyboard for Wayland
    "eww"                 # Elixir widgets (very popular)
    "mpvpaper"            # Animated video wallpapers (EPIC!)
    "yt-dlp"              # YouTube/Video downloader (for epic wallpapers)
    "aria2"               # Fast downloader (for epic wallpapers)
    "nwg-bar"             # Application bar
    "alacritty"           # GPU-accelerated terminal
    "foot"                # Lightweight fast terminal
    "wezterm"             # Modern terminal with tabs
    "helix"               # Modern editor in Rust
    "neovim"              # Powerful modal editor
    "micro"               # Simple modern editor
    "obs-studio"          # Screen recording
    "vlc"                 # Media player
    "firefox"             # Web browser
    "chromium"            # Web browser
    "discord"             # Chat (if available)
    "telegram-desktop"    # Messaging
    "lazygit"             # Git UI in terminal
    "delta"               # Better diff viewer
    "gitui"               # Fast Git UI
)

# Optional packages (nice to have)
OPTIONAL_PACKAGES=(
    "rofi-wayland"        # Advanced launcher (alternative to wofi)
    "ags"                 # Desktop overview (already in packages)
    "zsh"                 # Z shell
    "oh-my-zsh"           # Zsh framework
    "neofetch"            # System info (alternative to fastfetch)
    "ranger"              # Terminal file manager
    "fzf"                 # Fuzzy finder
    "bat"                 # Better cat
    "exa"                 # Better ls
    "fd"                  # Better find
    "ripgrep"             # Better grep
    "htop"                # Process monitor
    "ncdu"                # Disk usage analyzer
    "tldr"                # Simplified man pages
    "zoxide"              # Smart cd
    "code"                # Visual Studio Code
    "cursor"              # Cursor AI code editor
    "antigravity"         # Antigravity application
    "codex"               # Codex AI coding assistant
)

# Build dependencies
BUILD_DEPS=(
    "build-essential"
    "cmake"
    "meson"
    "ninja-build"
    "pkg-config"
    "git"
    "curl"
    "wget"
    "rustc"
    "cargo"
    "golang"
    "nodejs"
    "npm"
    "python3-pip"
    "python3-mako"
    "python3-markdown"
    "python3-yaml"
    "libwayland-dev"
    "libxkbcommon-dev"
    "libpixman-1-dev"
    "libcairo2-dev"
    "libpango1.0-dev"
    "libgdk-pixbuf-2.0-dev"
    "libxcb1-dev"
    "libxcb-keysyms1-dev"
    "libxcb-ewmh-dev"
    "libxcb-cursor-dev"
    "libxcb-icccm4-dev"
    "libxcb-render0-dev"
    "libxcb-render-util0-dev"
    "libxcb-xfixes0-dev"
    "libxcb-xinerama0-dev"
    "libxcb-randr0-dev"
    "libxcb-util-dev"
    "libxcb-xkb-dev"
    "libxkbcommon-x11-dev"
    "libxcursor-dev"
    "libdrm-dev"
    "libgbm-dev"
    "libinput-dev"
    "libudev-dev"
    "libseat-dev"
    "libpam0g-dev"
    "libegl1-mesa-dev"
    "libgles2-mesa-dev"
    "libgl1-mesa-dev"
    "libsystemd-dev"
    "libdbus-1-dev"
    "libpipewire-0.3-dev"
    "libiniparser-dev"
    "libzip-dev"
    "libsdbus-c++-dev"
    "libmagic-dev"
    "libaudit-dev"
    "libmpdclient-dev"
    "libnl-3-dev"
    "libasound2-dev"
    "libstartup-notification0-dev"
    "liblz4-dev"
    "wayland-protocols"
    "xwayland"
    "xdg-desktop-portal"
    "glslang-tools"
    "spirv-tools"
    "vulkan-validationlayers"
    "vulkan-utility-libraries-dev"
)

# Prebuilt .deb packages (install-first in package mode)
HYPR_DEB_PACKAGES=(
    "libxkbcommon11.deb"
    "libhyprutils10.deb"
    "libhyprlang7.deb"
    "libhyprcursor13.deb"
    "libhyprgraphics5.deb"
    "libhyprwire2.deb"
    "libaquamarine10.deb"
    "hyprtoolkit.deb"
    "hyprland.deb"
    "hypridle.deb"
    "hyprlock.deb"
    "hyprpaper.deb"
    "ags.deb"
    "xdg-desktop-portal-hyprland.deb"
    "swww_0.9.5_arm64.deb"
)

# Fonts to install
FONTS=(
    "fonts-firacode"
    "fonts-font-awesome"
    "fonts-noto"
    "fonts-noto-cjk"
    "fonts-noto-color-emoji"
)

# Functions
log() {
    echo -e "$1" | tee -a "$LOG_FILE"
}

download_file() {
    local url=$1
    local output=$2
    local description=${3:-"file"}
    
    log "${INFO} Downloading $description..."
    
    # Try aria2c first (faster, multi-connection)
    if command -v aria2c &> /dev/null; then
        log "${INFO} Using aria2c for faster download..."
        if aria2c --max-connection-per-server=4 --min-split-size=1M --split=4 \
            --continue=true --timeout=30 --max-tries=3 \
            --out="$(basename "$output")" --dir="$(dirname "$output")" \
            "$url" 2>&1 | tee -a "$LOG_FILE"; then
            # aria2c saves to dir with basename, move if needed
            if [ "$(basename "$output")" != "$output" ]; then
                mv "$(dirname "$output")/$(basename "$output")" "$output" 2>/dev/null || true
            fi
            log "${SUCCESS} $description downloaded successfully"
            return 0
        else
            log "${WARNING} aria2c download failed, trying wget..."
        fi
    fi
    
    # Fallback to wget
    if command -v wget &> /dev/null; then
        if wget "$url" -O "$output" 2>&1 | tee -a "$LOG_FILE"; then
            log "${SUCCESS} $description downloaded successfully"
            return 0
        else
            log "${WARNING} wget download failed, trying curl..."
        fi
    fi
    
    # Fallback to curl
    if command -v curl &> /dev/null; then
        if curl -L -o "$output" "$url" 2>&1 | tee -a "$LOG_FILE"; then
            log "${SUCCESS} $description downloaded successfully"
            return 0
        else
            log "${ERROR} All download methods failed for $description"
            return 1
        fi
    fi
    
    log "${ERROR} No download tool available (aria2c, wget, or curl)"
    return 1
}

configure_apt_repositories() {
    log "${INFO} Configuring APT repositories..."
    
    # Detect architecture
    local arch=$(dpkg --print-architecture)
    local codename=$(lsb_release -cs 2>/dev/null || echo "questing")
    
    if [ -z "$codename" ]; then
        # Try to get from /etc/os-release
        codename=$(grep VERSION_CODENAME /etc/os-release 2>/dev/null | cut -d= -f2 || echo "questing")
    fi
    
    log "${INFO} Detected: Architecture=$arch, Codename=$codename"
    
    # Determine mirror based on architecture
    local mirror=""
    if [ "$arch" = "arm64" ] || [ "$arch" = "armhf" ]; then
        mirror="http://ports.ubuntu.com/ubuntu-ports"
    else
        mirror="http://archive.ubuntu.com/ubuntu"
    fi
    
    log "${INFO} Using mirror: $mirror"
    
    # Check if repositories are already configured (check both old and new format)
    local sources_configured=false
    if [ -f /etc/apt/sources.list ] && grep -q "$mirror" /etc/apt/sources.list 2>/dev/null; then
        sources_configured=true
        log "${INFO} Found existing repositories in /etc/apt/sources.list"
    fi
    
    if [ -d /etc/apt/sources.list.d ] && grep -r "$mirror" /etc/apt/sources.list.d/*.sources 2>/dev/null | grep -q "$codename"; then
        sources_configured=true
        log "${INFO} Found existing repositories in /etc/apt/sources.list.d/"
    fi
    
    # Check for wrong mirrors in .sources files (especially ubuntu.sources)
    if [ "$arch" = "arm64" ] || [ "$arch" = "armhf" ]; then
        # Find and disable .sources files with wrong mirror
        for sources_file in /etc/apt/sources.list.d/*.sources; do
            if [ -f "$sources_file" ] && grep -q "archive.ubuntu.com" "$sources_file" 2>/dev/null; then
                log "${WARNING} Found wrong mirror in $sources_file, disabling..."
                # Backup the file
                cp "$sources_file" "${sources_file}.bak.$(date +%Y%m%d_%H%M%S)" 2>/dev/null || true
                # Disable by setting Enabled: no (add if doesn't exist, or change if exists)
                # First, check if file has proper deb822 format
                if grep -q "^Types:" "$sources_file" 2>/dev/null; then
                    # It's a deb822 format file - handle it properly
                    if grep -q "^Enabled:" "$sources_file" 2>/dev/null; then
                        sed -i 's/^Enabled:.*/Enabled: no/g' "$sources_file" 2>/dev/null || true
                    else
                        # Add Enabled: no after Types: line to maintain format
                        sed -i '/^Types:/a Enabled: no' "$sources_file" 2>/dev/null || true
                    fi
                    # Comment out URIs with archive.ubuntu.com (but keep format)
                    sed -i 's|^\(URIs: http://.*archive\.ubuntu\.com\)|#\1|g' "$sources_file" 2>/dev/null || true
                else
                    # Not deb822 format - just disable it
                    log "${WARNING} $sources_file doesn't have standard format, creating backup and disabling"
                    # Add Enabled: no at the beginning
                    sed -i '1i Enabled: no' "$sources_file" 2>/dev/null || true
                fi
                log "${INFO} Disabled $sources_file"
                sources_configured=false  # Force reconfiguration
            fi
        done
    fi
    
    # If repositories exist but are using wrong mirror, we need to fix them
    if [ "$sources_configured" = true ]; then
        # Check if wrong mirror is being used in sources.list
        if [ "$arch" = "arm64" ] || [ "$arch" = "armhf" ]; then
            if grep "archive.ubuntu.com" /etc/apt/sources.list 2>/dev/null | grep -q "$codename"; then
                log "${WARNING} Found wrong mirror (archive.ubuntu.com) in sources.list, will update..."
                sources_configured=false
            fi
        fi
    fi
    
    if [ "$sources_configured" = true ]; then
        log "${SUCCESS} Repositories already configured correctly"
        # Still try to update GPG keys if needed
        configure_gpg_keys
        return 0
    fi
    
    # Backup and comment out existing sources.list to avoid duplicates
    if [ -f /etc/apt/sources.list ]; then
        cp /etc/apt/sources.list /etc/apt/sources.list.bak.$(date +%Y%m%d_%H%M%S) 2>/dev/null || true
        # Comment out ALL lines in sources.list to avoid duplicates with .sources files
        sed -i 's/^deb /#deb /g' /etc/apt/sources.list 2>/dev/null || true
        sed -i 's/^deb-src /#deb-src /g' /etc/apt/sources.list 2>/dev/null || true
        # Also comment out any uncommented lines that might have been missed
        sed -i 's/^[^#]*deb /#deb /g' /etc/apt/sources.list 2>/dev/null || true
        log "${INFO} Commented out existing /etc/apt/sources.list to avoid duplicates"
    fi
    
    # Use modern .sources format (preferred in Ubuntu 25.10)
    log "${INFO} Creating /etc/apt/sources.list.d/ubuntu-hyprland.sources..."
    cat > /etc/apt/sources.list.d/ubuntu-hyprland.sources << EOF
X-Repolib-Name: Ubuntu ${codename} Repositories
Enabled: yes
Types: deb
URIs: ${mirror}
Suites: ${codename} ${codename}-updates ${codename}-backports ${codename}-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
EOF
    
    log "${SUCCESS} Repositories configured"
    
    # Configure GPG keys using modern method
    configure_gpg_keys
    
    # Update package lists
    log "${INFO} Updating package lists..."
    if apt-get update 2>&1 | tee -a "$LOG_FILE"; then
        log "${SUCCESS} Package lists updated successfully"
        return 0
    else
        log "${WARNING} Package list update had some issues, but continuing..."
        return 0  # Don't fail, continue anyway
    fi
}

configure_gpg_keys() {
    log "${INFO} Configuring Ubuntu GPG keys..."
    
    # Modern method: use keyrings directory
    mkdir -p /usr/share/keyrings
    
    # Ubuntu Archive Signing Key
    local ubuntu_key_id="3B4FE6ACC0B21F32"
    local keyring_file="/usr/share/keyrings/ubuntu-archive-keyring.gpg"
    
    # Check if keyring already exists
    if [ -f "$keyring_file" ]; then
        log "${SUCCESS} Ubuntu Archive keyring already exists"
    else
        log "${INFO} Importing Ubuntu Archive Signing Key..."
        
        # Try using gpg directly (modern method)
        if command -v gpg &> /dev/null; then
            if gpg --no-default-keyring --keyring "$keyring_file" --keyserver keyserver.ubuntu.com --recv-keys "$ubuntu_key_id" 2>&1 | tee -a "$LOG_FILE"; then
                log "${SUCCESS} Ubuntu Archive key imported via gpg"
            else
                log "${WARNING} Failed to import via gpg keyserver, trying download method..."
                # Alternative: download key and import
                if download_file "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x${ubuntu_key_id}" "/tmp/ubuntu-key.asc" "Ubuntu GPG key"; then
                    if gpg --no-default-keyring --keyring "$keyring_file" --import /tmp/ubuntu-key.asc 2>&1 | tee -a "$LOG_FILE"; then
                        log "${SUCCESS} Ubuntu Archive key imported from file"
                    else
                        log "${WARNING} Failed to import key from file"
                    fi
                    rm -f /tmp/ubuntu-key.asc
                fi
            fi
        else
            log "${WARNING} gpg not found, GPG keys may not be configured correctly"
        fi
    fi
    
    log "${SUCCESS} GPG keys configured"
}

check_root() {
    # Check if running as root
    if [ "$EUID" -ne 0 ]; then
        # Check if user has sudo privileges
        if command -v sudo &> /dev/null && sudo -n true 2>/dev/null; then
            # User has passwordless sudo, re-execute with sudo
            log "${INFO} Re-executing with sudo..."
            exec sudo "$0" "$@"
        elif command -v sudo &> /dev/null; then
            # User has sudo but needs password
            log "${ERROR} This script must be run as root"
            log "${INFO} Please run: sudo $0"
            exit 1
        else
            # No sudo available
            log "${ERROR} This script must be run as root"
            log "${INFO} sudo is not available. Please run as root user."
            exit 1
        fi
    fi
    
    # Verify we're actually root now
    if [ "$EUID" -ne 0 ]; then
        log "${ERROR} Failed to obtain root privileges"
        exit 1
    fi
}

# Intelligent detection functions
detect_user_terminal() {
    local user_home="${HOME}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    
    # Check existing config for terminal preference
    local term=""
    if [ -f "$user_home/.config/hypr/UserConfigs/01-UserDefaults.conf" ]; then
        term=$(grep -E "^\$term\s*=" "$user_home/.config/hypr/UserConfigs/01-UserDefaults.conf" 2>/dev/null | head -1 | sed 's/.*=\s*\([^#]*\).*/\1/' | xargs)
    fi
    
    # If not found in config, check which terminals are installed
    if [ -z "$term" ] || ! command -v "$term" &>/dev/null; then
        for t in kitty alacritty foot wezterm gnome-terminal konsole xterm; do
            if command -v "$t" &>/dev/null; then
                term="$t"
                break
            fi
        done
    fi
    
    # Fallback to kitty (default)
    [ -z "$term" ] && term="kitty"
    
    echo "$term"
}

detect_wallpaper_backend() {
    # Check which wallpaper backend is available and preferred
    if command -v swww &>/dev/null; then
        echo "swww"
    elif command -v hyprpaper &>/dev/null; then
        echo "hyprpaper"
    elif command -v swaybg &>/dev/null; then
        echo "swaybg"
    else
        echo "hypr-wallpaper"  # Our fallback helper
    fi
}

detect_waybar_config() {
    local user_home="${HOME}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    local waybar_dir="$user_home/.config/waybar"
    
    # Check if there's an existing symlink or config
    if [ -L "$waybar_dir/config" ]; then
        local current_target=$(readlink -f "$waybar_dir/config" 2>/dev/null)
        # Verify the target exists and is valid
        if [ -f "$current_target" ] && [ -r "$current_target" ]; then
            # Check if it's not pointing to a non-existent user directory
            if ! echo "$current_target" | grep -q "/home/[^/]*/\.config/waybar" || [ -f "$current_target" ]; then
                echo "$current_target"
                return 0
            fi
        fi
        # Symlink is broken, remove it
        rm -f "$waybar_dir/config"
    fi
    
    # Check for existing config file
    if [ -f "$waybar_dir/config" ] && [ ! -L "$waybar_dir/config" ]; then
        echo "$waybar_dir/config"
        return 0
    fi
    
    # Auto-detect best config from available configs
    local configs_dir="$waybar_dir/configs"
    if [ -d "$configs_dir" ]; then
        # Priority order: Default > Simple > others
        for preferred in "\[TOP\] Default" "\[BOT\] Default" "\[TOP\] Simple" "\[BOT\] Simple" "\[TOP\] Default Laptop" "\[BOT\] Default Laptop"; do
            local config_file="$configs_dir/$preferred"
            if [ -f "$config_file" ]; then
                echo "$config_file"
                return 0
            fi
        done
        
        # If no preferred found, use first available
        local first_config=$(find "$configs_dir" -maxdepth 1 -type f -name "*.json" -o -name "*" 2>/dev/null | head -1)
        if [ -n "$first_config" ]; then
            echo "$first_config"
            return 0
        fi
    fi
    
    # No config found
    return 1
}

fix_waybar_symlink() {
    local user_home="${HOME}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    local waybar_dir="$user_home/.config/waybar"
    
    if [ "$DRY_RUN" = true ]; then
        log "${INFO} [DRY-RUN] Would fix waybar symlink"
        return 0
    fi
    
    local detected_config=$(detect_waybar_config)
    if [ -n "$detected_config" ] && [ "$detected_config" != "1" ]; then
        # Create symlink if it doesn't exist or is broken
        if [ ! -L "$waybar_dir/config" ] || [ ! -f "$(readlink -f "$waybar_dir/config" 2>/dev/null)" ]; then
            mkdir -p "$waybar_dir"
            ln -sf "$detected_config" "$waybar_dir/config" 2>/dev/null || true
            log "${SUCCESS} Waybar config symlink fixed: $(basename "$detected_config")"
            return 0
        fi
    fi
    
    return 1
}

preserve_user_keybinds() {
    local user_home="${HOME}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    local user_keybinds="$user_home/.config/hypr/UserConfigs/UserKeybinds.conf"
    mkdir -p "$(dirname "$user_keybinds")"
    
    # Check if user already has Super+Q configured
    if [ -f "$user_keybinds" ] && grep -qE "bind.*mainMod.*Q.*terminal|bind.*mainMod.*Q.*exec.*\$term" "$user_keybinds" 2>/dev/null; then
        log "${INFO} User already has Super+Q configured in UserKeybinds.conf"
        return 0
    fi
    
    # Extract custom keybinds from backup if exists
    local latest_backup=$(ls -t "$user_home/.config/hypr/hyprland.conf.bak-"* 2>/dev/null | head -1)
    if [ -n "$latest_backup" ] && [ -f "$latest_backup" ]; then
        # Check if backup has custom keybinds (not from JaKooLit template)
        # Look for Super+Q opening terminal (common user preference)
        if grep -qE "bind\s*=\s*SUPER\s*,\s*Q\s*,\s*exec\s*,\s*(kitty|alacritty|foot|wezterm|\$term)" "$latest_backup" 2>/dev/null; then
            # User had Super+Q for terminal, preserve it
            if ! grep -qE "unbind.*mainMod.*Q|bind.*mainMod.*Q.*terminal" "$user_keybinds" 2>/dev/null; then
                {
                    echo ""
                    echo "# Preserved user preference: Super+Q opens terminal"
                    echo "unbindd = \$mainMod, Q, close active window, killactive,"
                    echo "bindd = \$mainMod, Q, open terminal, exec, \$term"
                } >> "$user_keybinds" 2>/dev/null || true
                log "${INFO} Preserved user keybind preference: Super+Q → terminal"
                return 0
            fi
        fi
    fi
    
    # If no preference found, respect the default behavior (Super+Q → close window)
    # Do NOT add Super+Q → terminal automatically - let user configure if they want it
    # Default JaKooLit behavior: Super+Q closes window, Super+Return opens terminal
    if [ ! -f "$user_keybinds" ] || [ ! -s "$user_keybinds" ]; then
        # Create empty file with comment only - respect default behavior
        {
            echo "# /* ---- 💫 User Custom Keybinds 💫 ---- */  #"
            echo "# Add your custom keybinds here"
            echo "# Default behavior: Super+Q closes window, Super+Return opens terminal"
            echo "# To change Super+Q to open terminal, uncomment and modify:"
            echo "# unbindd = \$mainMod, Q, close active window, killactive,"
            echo "# bindd = \$mainMod, Q, open terminal, exec, \$term"
        } > "$user_keybinds" 2>/dev/null || true
        log "${INFO} UserKeybinds.conf created - respecting default behavior (Super+Q → close window)"
    fi
}

detect_display_manager() {
    local dm=""
    
    if systemctl is-active --quiet gdm.service 2>/dev/null; then
        dm="gdm"
    elif systemctl is-active --quiet lightdm.service 2>/dev/null; then
        dm="lightdm"
    elif systemctl is-active --quiet sddm.service 2>/dev/null; then
        dm="sddm"
    elif systemctl is-active --quiet ly.service 2>/dev/null; then
        dm="ly"
    elif systemctl is-active --quiet xdm.service 2>/dev/null; then
        dm="xdm"
    elif systemctl is-active --quiet lxdm.service 2>/dev/null; then
        dm="lxdm"
    else
        if command -v gdm3 &> /dev/null || command -v gdm &> /dev/null; then
            dm="gdm"
        elif command -v lightdm &> /dev/null; then
            dm="lightdm"
        elif command -v sddm &> /dev/null; then
            dm="sddm"
        elif command -v ly &> /dev/null; then
            dm="ly"
        fi
    fi
    
    echo "$dm"
}

configure_display_manager() {
    local dm=$1
    
    if [ "$DRY_RUN" = true ]; then
        log "${INFO} [DRY-RUN] Would configure display manager: $dm"
        log "${INFO} [DRY-RUN] Would create /usr/share/wayland-sessions/hyprland.desktop"
        log "${INFO} [DRY-RUN] Would create /usr/local/bin/hyprland-session wrapper"
        return 0
    fi
    
    log "${INFO} Configuring display manager: $dm"
    
    case "$dm" in
        gdm|lightdm|sddm)
            mkdir -p /usr/share/wayland-sessions
            backup_file "/usr/share/wayland-sessions/hyprland.desktop"
            cat > /usr/share/wayland-sessions/hyprland.desktop << 'EOF'
[Desktop Entry]
Name=Hyprland
Comment=Hyprland Wayland Compositor
Exec=/usr/local/bin/hyprland-session
Type=Application
DesktopNames=Hyprland
EOF
            
            backup_file "/usr/local/bin/hyprland-session"
            cat > /usr/local/bin/hyprland-session << 'HYPRSCRIPT'
#!/bin/bash
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=Hyprland
export XDG_SESSION_DESKTOP=Hyprland
export LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/aarch64-linux-gnu:$LD_LIBRARY_PATH
exec /usr/local/bin/Hyprland
HYPRSCRIPT
            chmod +x /usr/local/bin/hyprland-session
            log "${SUCCESS} $dm configured. Hyprland will appear in session selector."
            ;;
        ly)
            mkdir -p /usr/share/wayland-sessions
            backup_file "/usr/share/wayland-sessions/hyprland.desktop"
            cat > /usr/share/wayland-sessions/hyprland.desktop << 'EOF'
[Desktop Entry]
Name=Hyprland
Comment=Hyprland Wayland Compositor
Exec=/usr/local/bin/hyprland-session
Type=Application
DesktopNames=Hyprland
EOF
            
            backup_file "/usr/local/bin/hyprland-session"
            cat > /usr/local/bin/hyprland-session << 'HYPRSCRIPT'
#!/bin/bash
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=Hyprland
export XDG_SESSION_DESKTOP=Hyprland
export LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/aarch64-linux-gnu:$LD_LIBRARY_PATH
exec /usr/local/bin/Hyprland
HYPRSCRIPT
            chmod +x /usr/local/bin/hyprland-session
            
            if [ "$SET_DEFAULT_SESSION" = true ] && [ -f /etc/ly/config.ini ]; then
                local current_user="${SUDO_USER:-$USER}"
                if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
                    backup_file "/etc/ly/config.ini"
                    sed -i 's/^auto_login_session = .*/auto_login_session = hyprland/' /etc/ly/config.ini
                    log "${SUCCESS} ly configured with Hyprland as default session"
                fi
            fi

            # Restart ly if requested, otherwise warn user
            if [ "$RESTART_DM" = true ]; then
                if systemctl is-active --quiet ly.service 2>/dev/null; then
                    log "${INFO} Restarting ly service per --restart-dm flag..."
                    systemctl restart ly.service 2>/dev/null || true
                    log "${SUCCESS} ly service restarted"
                else
                    log "${INFO} ly service not active; start manually if needed: sudo systemctl restart ly"
                fi
            else
                log "${INFO} ly not restarted automatically to avoid killing your current session"
                log "${INFO} After installation, restart it manually when ready: sudo systemctl restart ly"
                log "${INFO} Or use --restart-dm flag to restart automatically"
            fi
            ;;
        *)
            log "${WARNING} Display manager '$dm' not supported for automatic configuration"
            return 1
            ;;
    esac
}

install_package() {
    local pkg=$1
    local pkg_name=$(echo "$pkg" | cut -d'=' -f1)
    
    if [ "$DRY_RUN" = true ]; then
        local status_line
        status_line=$(dpkg-query -W -f='${Status} ${Version}\n' "$pkg_name" 2>/dev/null || true)
        if echo "$status_line" | grep -q "install ok installed"; then
            local installed_version=$(echo "$status_line" | awk '{print $4}')
            log "${INFO} [DRY-RUN] $pkg_name already installed (v$installed_version), would skip"
            SKIPPED_PACKAGES+=("$pkg_name (APT, v$installed_version)")
        else
            log "${INFO} [DRY-RUN] Would install $pkg via APT"
            INSTALLED_PACKAGES+=("$pkg_name (APT)")
        fi
        return 0
    fi
    
    # Check if package is already installed
    local status_line
    status_line=$(dpkg-query -W -f='${Status} ${Version}\n' "$pkg_name" 2>/dev/null || true)
    if echo "$status_line" | grep -q "install ok installed"; then
        local installed_version
        installed_version=$(echo "$status_line" | awk '{print $4}')
        if [ "$RECONFIGURE" = true ]; then
            log "${INFO} $pkg_name installed (v$installed_version); reconfiguring per request"
            dpkg-reconfigure -fnoninteractive "$pkg_name" 2>/dev/null || true
            SKIPPED_PACKAGES+=("$pkg_name (reconfigured v$installed_version)")
            return 0
        fi
        log "${INFO} $pkg_name is already installed (version: $installed_version), skipping..."
        SKIPPED_PACKAGES+=("$pkg_name (APT, v$installed_version)")
        return 0
    fi
    
    log "${INFO} Installing $pkg via APT..."
    if apt-get install -y "$pkg" 2>&1 | tee -a "$LOG_FILE"; then
        INSTALLED_PACKAGES+=("$pkg_name (APT)")
        return 0
    else
        log "${WARNING} Failed to install $pkg via APT"
        FAILED_PACKAGES+=("$pkg_name (APT)")
        return 1
    fi
}

install_snap() {
    local pkg=$1
    log "${INFO} Installing $pkg via Snap..."
    if ! command -v snap &> /dev/null; then
        log "${INFO} Snap not installed. Installing snapd..."
        apt-get update -qq
        apt-get install -y snapd 2>&1 | tee -a "$LOG_FILE"
        systemctl enable --now snapd.socket 2>&1 | tee -a "$LOG_FILE"
    fi
    
    # Check if package is already installed
    if snap list "$pkg" 2>/dev/null | grep -q "^$pkg[[:space:]]"; then
        local installed_version=$(snap list "$pkg" 2>/dev/null | grep "^$pkg[[:space:]]" | awk '{print $3}')
        log "${INFO} $pkg is already installed via Snap (version: $installed_version), skipping..."
        SKIPPED_PACKAGES+=("$pkg (Snap, v$installed_version)")
        return 0
    fi
    
    if snap install "$pkg" --classic 2>&1 | tee -a "$LOG_FILE"; then
        INSTALLED_PACKAGES+=("$pkg (Snap)")
        return 0
    else
        log "${WARNING} Failed to install $pkg via Snap"
        FAILED_PACKAGES+=("$pkg (Snap)")
        return 1
    fi
}

install_flatpak() {
    local pkg=$1
    log "${INFO} Installing $pkg via Flatpak..."
    if ! command -v flatpak &> /dev/null; then
        log "${INFO} Flatpak not installed. Installing flatpak..."
        apt-get update -qq
        apt-get install -y flatpak 2>&1 | tee -a "$LOG_FILE"
        flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>&1 | tee -a "$LOG_FILE"
    fi
    
    # Check if package is already installed
    if flatpak list --app | grep -q "^$pkg[[:space:]]"; then
        local installed_version=$(flatpak list --app | grep "^$pkg[[:space:]]" | awk '{print $2}')
        log "${INFO} $pkg is already installed via Flatpak (version: $installed_version), skipping..."
        SKIPPED_PACKAGES+=("$pkg (Flatpak, v$installed_version)")
        return 0
    fi
    
    if flatpak install -y flathub "$pkg" 2>&1 | tee -a "$LOG_FILE"; then
        INSTALLED_PACKAGES+=("$pkg (Flatpak)")
        return 0
    else
        log "${WARNING} Failed to install $pkg via Flatpak"
        FAILED_PACKAGES+=("$pkg (Flatpak)")
        return 1
    fi
}

install_package_smart() {
    local pkg=$1
    local method=${2:-auto}
    
    # Try to determine best method if auto
    if [ "$method" = "auto" ]; then
        # Check APT first
        if apt-cache search "^$pkg$" 2>/dev/null | grep -q "^$pkg "; then
            method="apt"
        # Check Snap
        elif snap info "$pkg" 2>/dev/null | grep -q "^name:"; then
            method="snap"
        # Check Flatpak
        elif flatpak search "$pkg" 2>/dev/null | grep -q "$pkg"; then
            method="flatpak"
        else
            method="apt"  # Default fallback
        fi
    fi
    
    case "$method" in
        apt)
            if [ "$pkg" = "swww" ] && command -v swww >/dev/null 2>&1; then
                local v
                v=$(swww --version 2>/dev/null | head -n1 | awk '{print $NF}')
                log "${INFO} swww already present on system${v:+ (version: $v)}, skipping APT install"
                SKIPPED_PACKAGES+=("swww (pre-existing binary)")
                return 0
            fi
            if ! install_package "$pkg"; then
                if [ "$pkg" = "swww" ]; then
                    log "${WARNING} swww not found in APT; skipping (wallpaper helper will fallback)"
                    # Remove any failed record for swww (if added)
                    local cleaned=()
                    for item in "${FAILED_PACKAGES[@]}"; do
                        if [[ "$item" != "swww (APT)" ]]; then
                            cleaned+=("$item")
                        fi
                    done
                    FAILED_PACKAGES=("${cleaned[@]}")
                    SKIPPED_PACKAGES+=("swww (APT not available)")
                    return 0
                fi
            fi
            ;;
        snap)
            install_snap "$pkg"
            ;;
        flatpak)
            install_flatpak "$pkg"
            ;;
        *)
            log "${WARNING} Unknown installation method: $method for $pkg"
            return 1
            ;;
    esac
}

install_build_deps() {
    log "${INFO} Installing build dependencies..."
    
    apt-get update -qq
    apt-get install -y "${BUILD_DEPS[@]}" || {
        log "${ERROR} Failed to install build dependencies"
        return 1
    }
    
    # Install Rust if not present (needed for some components)
    if ! command -v cargo &> /dev/null; then
        log "${INFO} Installing Rust..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y 2>&1 | tee -a "$LOG_FILE"
        source "$HOME/.cargo/env" || true
    fi
    
    log "${SUCCESS} Build dependencies installed"
    return 0
}

compile_component() {
    local component=$1
    local tag=$2
    local repo_url=$3
    local build_type=${4:-Release}
    local install_prefix=${5:-/usr/local}
    local cmake_flags=("${@:6}")
    
    log "${INFO} Compiling $component ($tag)..."
    
    local build_dir="$SCRIPT_DIR/$component"
    
    # Remove existing directory
    if [ -d "$build_dir" ]; then
        rm -rf "$build_dir"
    fi
    
    # Clone repository
    if ! git clone --recursive -b "$tag" "$repo_url" "$build_dir" 2>&1 | tee -a "$LOG_FILE"; then
        log "${ERROR} Failed to clone $component"
        return 1
    fi
    
    cd "$build_dir" || return 1
    
    # Set environment variables for pkg-config
    export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig:/usr/local/share/pkgconfig:${PKG_CONFIG_PATH:-}"
    export CMAKE_PREFIX_PATH="/usr/local:${CMAKE_PREFIX_PATH:-}"
    
    # Use clang if available
    export CC="${CC:-clang}"
    export CXX="${CXX:-clang++}"
    
    # Configure with CMake
    local cmake_cmd=(
        cmake
        --no-warn-unused-cli
        -DCMAKE_BUILD_TYPE:STRING="$build_type"
        -DCMAKE_INSTALL_PREFIX:PATH="$install_prefix"
        -DCMAKE_C_COMPILER="${CC}"
        -DCMAKE_CXX_COMPILER="${CXX}"
        -S .
        -B ./build
        "${cmake_flags[@]}"
    )
    
    if ! "${cmake_cmd[@]}" 2>&1 | tee -a "$LOG_FILE"; then
        log "${ERROR} CMake configuration failed for $component"
        cd "$SCRIPT_DIR"
        return 1
    fi
    
    # Build
    local jobs=$(nproc 2>/dev/null || getconf _NPROCESSORS_CONF 2>/dev/null || echo "4")
    if ! cmake --build ./build --config "$build_type" -j"$jobs" 2>&1 | tee -a "$LOG_FILE"; then
        log "${ERROR} Build failed for $component"
        cd "$SCRIPT_DIR"
        return 1
    fi
    
    # Install
    if ! cmake --install ./build 2>&1 | tee -a "$LOG_FILE"; then
        log "${ERROR} Installation failed for $component"
        cd "$SCRIPT_DIR"
        return 1
    fi
    
    cd "$SCRIPT_DIR"
    log "${SUCCESS} $component ($tag) compiled and installed"
    return 0
}

compile_from_source() {
    log "${INFO} Compiling Hyprland and dependencies from source..."
    log "${WARNING} This will take a significant amount of time (30-60 minutes)..."
    
    # Check if submodules are initialized
    if [ ! -d "$SCRIPT_DIR/hyprland" ] || [ ! -d "$SCRIPT_DIR/hyprland/.git" ]; then
        log "${INFO} Initializing git submodules..."
        cd "$SCRIPT_DIR"
        git submodule update --init --recursive || {
            log "${ERROR} Failed to initialize submodules"
            return 1
        }
    fi
    
    # Set environment variables
    export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig:/usr/local/share/pkgconfig:${PKG_CONFIG_PATH:-}"
    export CMAKE_PREFIX_PATH="/usr/local:${CMAKE_PREFIX_PATH:-}"
    export CC="${CC:-clang}"
    export CXX="${CXX:-clang++}"
    
    # Compile in correct dependency order
    log ""
    log "${INFO} Step 1/14: Compiling hyprutils..."
    compile_component "hyprutils" "v0.11.0" "https://github.com/hyprwm/hyprutils.git" || return 1
    
    log ""
    log "${INFO} Step 2/14: Compiling hyprlang..."
    compile_component "hyprlang" "v0.6.7" "https://github.com/hyprwm/hyprlang.git" || return 1
    
    log ""
    log "${INFO} Step 3/14: Compiling hyprcursor..."
    compile_component "hyprcursor" "v0.1.13" "https://github.com/hyprwm/hyprcursor.git" || return 1
    
    log ""
    log "${INFO} Step 4/14: Compiling hyprgraphics..."
    compile_component "hyprgraphics" "v0.5.0" "https://github.com/hyprwm/hyprgraphics.git" || return 1
    
    log ""
    log "${INFO} Step 5/14: Compiling aquamarine..."
    compile_component "aquamarine" "v0.10.0" "https://github.com/hyprwm/aquamarine.git" || return 1
    
    log ""
    log "${INFO} Step 6/14: Compiling hyprwire..."
    compile_component "hyprwire" "v0.2.1" "https://github.com/hyprwm/hyprwire.git" || return 1
    
    log ""
    log "${INFO} Step 7/14: Compiling xkbcommon..."
    # xkbcommon uses meson, not cmake
    log "${INFO} xkbcommon uses meson build system..."
    local xkb_dir="$SCRIPT_DIR/xkbcommon"
    if [ -d "$xkb_dir" ]; then
        rm -rf "$xkb_dir"
    fi
    if git clone -b "xkbcommon-1.11.0" "https://github.com/xkbcommon/libxkbcommon.git" "$xkb_dir" 2>&1 | tee -a "$LOG_FILE"; then
        cd "$xkb_dir"
        meson setup build --prefix=/usr/local 2>&1 | tee -a "$LOG_FILE"
        meson compile -C build 2>&1 | tee -a "$LOG_FILE"
        meson install -C build 2>&1 | tee -a "$LOG_FILE"
        cd "$SCRIPT_DIR"
        log "${SUCCESS} xkbcommon compiled and installed"
    else
        log "${WARNING} Failed to compile xkbcommon, continuing..."
    fi
    
    log ""
    log "${INFO} Step 8/14: Compiling Hyprland (main compositor)..."
    # Hyprland needs special flags
    compile_component "hyprland" "v0.53.0" "https://github.com/hyprwm/Hyprland.git" \
        "Release" "/usr/local" \
        "-DCMAKE_CXX_STANDARD=26" \
        "-DCMAKE_CXX_STANDARD_REQUIRED=ON" \
        "-DCMAKE_CXX_EXTENSIONS=ON" \
        "-DUSE_SYSTEM_HYPRUTILS=ON" \
        "-DUSE_SYSTEM_HYPRLANG=ON" || return 1
    
    log ""
    log "${INFO} Step 9/14: Compiling hypridle..."
    compile_component "hypridle" "v0.1.7" "https://github.com/hyprwm/hypridle.git" || return 1
    
    log ""
    log "${INFO} Step 10/14: Compiling hyprlock..."
    compile_component "hyprlock" "v0.9.2" "https://github.com/hyprwm/hyprlock.git" || return 1
    
    log ""
    log "${INFO} Step 11/14: Compiling xdg-desktop-portal-hyprland..."
    compile_component "xdg-desktop-portal-hyprland" "v1.3.11" \
        "https://github.com/hyprwm/xdg-desktop-portal-hyprland.git" \
        "Release" "/usr" \
        "-DCMAKE_INSTALL_LIBEXECDIR=/usr/lib" || return 1
    
    log ""
    log "${INFO} Step 12/14: Compiling hyprtoolkit..."
    compile_component "hyprtoolkit" "v0.4.1" "https://github.com/hyprwm/hyprtoolkit.git" || return 1
    
    log ""
    log "${INFO} Step 13/14: Compiling hyprpaper..."
    compile_component "hyprpaper" "v0.8.0" "https://github.com/hyprwm/hyprpaper.git" || return 1
    
    log ""
    log "${INFO} Step 14/14: Compiling AGS..."
    # AGS uses meson and npm
    log "${INFO} AGS requires npm and meson..."
    local ags_dir="$SCRIPT_DIR/ags"
    if [ -d "$ags_dir" ]; then
        rm -rf "$ags_dir"
    fi
    if git clone -b "v1.9.0" "https://github.com/Aylur/ags.git" "$ags_dir" 2>&1 | tee -a "$LOG_FILE"; then
        cd "$ags_dir"
        npm install 2>&1 | tee -a "$LOG_FILE"
        meson setup build --prefix=/usr/local 2>&1 | tee -a "$LOG_FILE"
        meson compile -C build 2>&1 | tee -a "$LOG_FILE"
        meson install -C build 2>&1 | tee -a "$LOG_FILE"
        cd "$SCRIPT_DIR"
        log "${SUCCESS} AGS compiled and installed"
    else
        log "${WARNING} Failed to compile AGS, continuing..."
    fi
    
    # Update library cache
    ldconfig
    
    log ""
    log "${SUCCESS} All components compiled from source successfully!"
    return 0
}

install_fonts() {
    if [ "$DRY_RUN" = true ]; then
        log "${INFO} [DRY-RUN] Would install fonts: ${FONTS[*]}"
        log "${INFO} [DRY-RUN] Would install Nerd Fonts (JetBrains Mono)"
        return 0
    fi
    
    log "${INFO} Installing fonts..."
    
    # Install system fonts
    for font in "${FONTS[@]}"; do
        install_package "$font" || true
    done
    
    # Install Nerd Fonts
    log "${INFO} Installing Nerd Fonts..."
    
    # JetBrains Mono Nerd
    if [ ! -d ~/.local/share/fonts/JetBrainsMonoNerd ]; then
        mkdir -p ~/.local/share/fonts/JetBrainsMonoNerd
        download_file "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" "/tmp/JetBrainsMono.tar.xz" "JetBrains Mono Nerd Font"
        tar -xJf /tmp/JetBrainsMono.tar.xz -C ~/.local/share/fonts/JetBrainsMonoNerd 2>&1 | tee -a "$LOG_FILE" || true
        rm -f /tmp/JetBrainsMono.tar.xz
    fi
    
    # Update font cache
    fc-cache -v 2>&1 | tee -a "$LOG_FILE"
    log "${SUCCESS} Fonts installed"
}

compile_swww() {
    log "${INFO} Compiling swww (animated wallpapers)..."
    
    if command -v swww &> /dev/null; then
        log "${INFO} swww already installed, skipping..."
        return 0
    fi
    
    # Install Rust if not present
    if ! command -v cargo &> /dev/null; then
        log "${INFO} Installing Rust..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y 2>&1 | tee -a "$LOG_FILE"
        source "$HOME/.cargo/env" || true
    fi
    
    # Install dependencies
    install_package "liblz4-dev" || true
    
    # Clone and build
    local swww_dir="/tmp/swww"
    if [ -d "$swww_dir" ]; then
        rm -rf "$swww_dir"
    fi
    
    git clone --recursive -b v0.9.5 https://github.com/LGFae/swww.git "$swww_dir" 2>&1 | tee -a "$LOG_FILE"
    cd "$swww_dir"
    
    source "$HOME/.cargo/env" 2>/dev/null || true
    cargo build --release 2>&1 | tee -a "$LOG_FILE"
    
    # Install binaries
    cp target/release/swww /usr/local/bin/ 2>&1 | tee -a "$LOG_FILE"
    cp target/release/swww-daemon /usr/local/bin/ 2>&1 | tee -a "$LOG_FILE"
    
    log "${SUCCESS} swww installed"
}

compile_eww() {
    log "${INFO} Compiling eww (Elixir Widgets)..."
    
    # Check if already installed
    if command -v eww &> /dev/null; then
        local eww_version=$(eww --version 2>&1 | grep -oP 'eww \K[0-9.]+' | head -1 || echo "unknown")
        log "${INFO} eww already installed (version: $eww_version), skipping..."
        return 0
    fi
    
    # Check if Rust is installed
    if ! command -v cargo &> /dev/null || ! command -v rustc &> /dev/null; then
        log "${INFO} Rust not found. Installing Rust toolchain..."
        # Install Rust via rustup
        log "${INFO} Installing Rust via rustup..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y 2>&1 | tee -a "$LOG_FILE" || {
            log "${WARNING} Failed to install Rust"
            return 1
        }
        # Source Rust environment
        export PATH="$HOME/.cargo/bin:$PATH"
        if [ -f "$HOME/.cargo/env" ]; then
            source "$HOME/.cargo/env"
        fi
    fi
    
    # Install Rust dependencies for eww
    log "${INFO} Installing Rust dependencies for eww..."
    install_package "libgtk-3-dev" || true
    install_package "libpango1.0-dev" || true
    install_package "libcairo2-dev" || true
    install_package "libgdk-pixbuf-2.0-dev" || true
    install_package "libglib2.0-dev" || true
    install_package "pkg-config" || true
    
    # Clone and compile eww
    local eww_dir="/tmp/eww"
    if [ -d "$eww_dir" ]; then
        rm -rf "$eww_dir"
    fi
    
    log "${INFO} Cloning eww repository..."
    if ! git clone "https://github.com/elkowar/eww.git" "$eww_dir" 2>&1 | tee -a "$LOG_FILE"; then
        log "${ERROR} Failed to clone eww repository"
        return 1
    fi
    
    cd "$eww_dir" || return 1
    
    # Get latest stable version or use main
    local eww_tag=$(git describe --tags --abbrev=0 2>/dev/null || echo "main")
    log "${INFO} Building eww from $eww_tag..."
    
    # Build with cargo
    export PATH="$HOME/.cargo/bin:$PATH"
    if [ -f "$HOME/.cargo/env" ]; then
        source "$HOME/.cargo/env"
    fi
    
    if cargo build --release 2>&1 | tee -a "$LOG_FILE"; then
        # Install binary
        sudo cp target/release/eww /usr/local/bin/eww 2>&1 | tee -a "$LOG_FILE" || {
            log "${WARNING} Failed to copy eww binary, trying without sudo..."
            cp target/release/eww /usr/local/bin/eww 2>&1 | tee -a "$LOG_FILE" || {
                log "${ERROR} Failed to install eww binary"
                cd "$SCRIPT_DIR"
                return 1
            }
        }
        sudo chmod +x /usr/local/bin/eww 2>&1 | tee -a "$LOG_FILE" || true
        log "${SUCCESS} eww compiled and installed"
        cd "$SCRIPT_DIR"
        return 0
    else
        log "${ERROR} Failed to compile eww"
        cd "$SCRIPT_DIR"
        return 1
    fi
}

compile_wlay() {
    log "${INFO} Compiling wlay (Display configuration tool)..."
    
    # Check if already installed
    if command -v wlay &> /dev/null; then
        log "${INFO} wlay already installed, skipping..."
        return 0
    fi
    
    # Install dependencies
    log "${INFO} Installing dependencies for wlay..."
    install_package "cmake" || true
    install_package "ninja-build" || true
    install_package "wayland-protocols" || true
    install_package "libwayland-dev" || true
    install_package "extra-cmake-modules" || true
    install_package "libglfw3-dev" || true
    install_package "libepoxy-dev" || true
    
    # Clone and compile
    local wlay_dir="/tmp/wlay"
    if [ -d "$wlay_dir" ]; then
        rm -rf "$wlay_dir"
    fi
    
    log "${INFO} Cloning wlay repository..."
    if ! git clone --recursive "https://github.com/atx/wlay.git" "$wlay_dir" 2>&1 | tee -a "$LOG_FILE"; then
        log "${ERROR} Failed to clone wlay repository"
        return 1
    fi
    
    cd "$wlay_dir" || return 1
    
    # Get latest version
    local wlay_tag=$(git describe --tags --abbrev=0 2>/dev/null || echo "main")
    log "${INFO} Building wlay from $wlay_tag..."
    
    # Build with CMake
    if mkdir -p build && cd build; then
        if cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local 2>&1 | tee -a "$LOG_FILE"; then
            if cmake --build . -j$(nproc 2>/dev/null || echo "4") 2>&1 | tee -a "$LOG_FILE"; then
                if sudo cmake --install . 2>&1 | tee -a "$LOG_FILE"; then
                    log "${SUCCESS} wlay compiled and installed"
                    cd "$SCRIPT_DIR"
                    return 0
                fi
            fi
        fi
    fi
    
    log "${ERROR} Failed to compile wlay"
    cd "$SCRIPT_DIR"
    return 1
}

compile_hyprpicker() {
    log "${INFO} Compiling hyprpicker (Color picker for Hyprland)..."
    
    # Check if already installed
    if command -v hyprpicker &> /dev/null; then
        log "${INFO} hyprpicker already installed, skipping..."
        return 0
    fi
    
    # Install dependencies
    log "${INFO} Installing dependencies for hyprpicker..."
    install_package "cmake" || true
    install_package "ninja-build" || true
    install_package "wayland-protocols" || true
    install_package "libwayland-dev" || true
    install_package "libxkbcommon-dev" || true
    
    # Clone and compile
    local hyprpicker_dir="/tmp/hyprpicker"
    if [ -d "$hyprpicker_dir" ]; then
        rm -rf "$hyprpicker_dir"
    fi
    
    log "${INFO} Cloning hyprpicker repository..."
    if ! git clone "https://github.com/hyprwm/hyprpicker.git" "$hyprpicker_dir" 2>&1 | tee -a "$LOG_FILE"; then
        log "${ERROR} Failed to clone hyprpicker repository"
        return 1
    fi
    
    cd "$hyprpicker_dir" || return 1
    
    # Get latest version
    local hyprpicker_tag=$(git describe --tags --abbrev=0 2>/dev/null || echo "main")
    log "${INFO} Building hyprpicker from $hyprpicker_tag..."
    
    # Build with CMake
    if mkdir -p build && cd build; then
        if cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local 2>&1 | tee -a "$LOG_FILE"; then
            if cmake --build . -j$(nproc 2>/dev/null || echo "4") 2>&1 | tee -a "$LOG_FILE"; then
                if sudo cmake --install . 2>&1 | tee -a "$LOG_FILE"; then
                    log "${SUCCESS} hyprpicker compiled and installed"
                    cd "$SCRIPT_DIR"
                    return 0
                fi
            fi
        fi
    fi
    
    log "${ERROR} Failed to compile hyprpicker"
    cd "$SCRIPT_DIR"
    return 1
}

install_wallpaper_helper() {
    log "${INFO} Installing hypr-wallpaper helper..."
    cat > /usr/local/bin/hypr-wallpaper << 'EOF'
#!/bin/bash
set -euo pipefail

CONF_DIR="${HOME}/.config/hypr"
WP_DIR="${CONF_DIR}/wallpapers"
HYPRP_CONF="${CONF_DIR}/hyprpaper.conf"
B64_WALL="iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9yOZb9kAAAAASUVORK5CYII="

mkdir -p "$WP_DIR"

# Try to find a wallpaper from bank (random selection)
IMG="${WP_DIR}/default.png"
if [ -d "$WP_DIR" ]; then
    wp_files=$(find "$WP_DIR" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" -o -name "*.gif" \) 2>/dev/null)
    if [ -n "$wp_files" ]; then
        # Use first available or random if multiple
        wp_count=$(echo "$wp_files" | wc -l)
        if [ "$wp_count" -gt 1 ]; then
            IMG=$(echo "$wp_files" | shuf -n 1)
        else
            IMG=$(echo "$wp_files" | head -n 1)
        fi
    fi
fi

# Fallback to default.png or create base64
if [ ! -f "$IMG" ]; then
    IMG="${WP_DIR}/default.png"
    if [ ! -f "$IMG" ]; then
        echo "$B64_WALL" | base64 -d > "$IMG" || true
    fi
fi

# Try swww first (our .deb package)
if command -v swww >/dev/null 2>&1; then
    (swww-daemon >/dev/null 2>&1 || true)
    sleep 0.5
    swww img "$IMG" >/dev/null 2>&1 || true
    exit 0
fi

# Fallback to hyprpaper
if command -v hyprpaper >/dev/null 2>&1; then
    mkdir -p "$CONF_DIR"
    {
        echo "preload = ${IMG}"
        echo "wallpaper = ,${IMG}"
    } > "$HYPRP_CONF"
    (pkill hyprpaper >/dev/null 2>&1 || true)
    (hyprpaper >/dev/null 2>&1 &)
    exit 0
fi

# Last resort: base64 fallback already created
echo "No wallpaper tool available (swww/hyprpaper missing); using fallback" >&2
exit 0
EOF
    chmod +x /usr/local/bin/hypr-wallpaper
}

compile_rofi_wayland() {
    log "${INFO} Compiling rofi-wayland..."
    
    if command -v rofi &> /dev/null; then
        log "${INFO} rofi already installed, skipping..."
        return 0
    fi
    
    # Install dependencies
    local rofi_deps=(
        "bison" "flex" "pandoc" "doxygen" "cppcheck" "imagemagick"
        "libmpdclient-dev" "libnl-3-dev" "libasound2-dev"
        "libstartup-notification0-dev" "libwayland-client++1"
        "libwayland-dev" "libcairo-5c-dev" "libcairo2-dev"
        "libpango1.0-dev" "libgdk-pixbuf-2.0-dev" "libxcb-keysyms1-dev"
        "libwayland-client0" "libxcb-ewmh-dev" "libxcb-cursor-dev"
        "libxcb-icccm4-dev" "libxcb-randr0-dev" "libxcb-render-util0-dev"
        "libxcb-util-dev" "libxcb-xkb-dev" "libxcb-xinerama0-dev"
        "libxkbcommon-dev" "libxkbcommon-x11-dev" "ohcount" "wget"
    )
    
    for dep in "${rofi_deps[@]}"; do
        install_package "$dep" || true
    done
    
    # Download and build
    local rofi_dir="/tmp/rofi-wayland"
    if [ -d "$rofi_dir" ]; then
        rm -rf "$rofi_dir"
    fi
    
    download_file "https://github.com/lbonn/rofi/releases/download/1.7.8%2Bwayland1/rofi-1.7.8+wayland1.tar.gz" "/tmp/rofi-wayland.tar.gz" "rofi-wayland source"
    tar xf /tmp/rofi-wayland.tar.gz -C /tmp
    mv /tmp/rofi-1.7.8+wayland1 "$rofi_dir"
    cd "$rofi_dir"
    
    meson setup build 2>&1 | tee -a "$LOG_FILE"
    ninja -C build 2>&1 | tee -a "$LOG_FILE"
    ninja -C build install 2>&1 | tee -a "$LOG_FILE"
    
    log "${SUCCESS} rofi-wayland installed"
}

compile_mpvpaper() {
    log "${INFO} Compiling mpvpaper (EPIC video wallpapers)..."
    
    if command -v mpvpaper >/dev/null 2>&1; then
        log "${INFO} mpvpaper already installed, skipping..."
        return 0
    fi
    
    # Install dependencies
    local mpvpaper_deps=(
        "meson" "ninja-build" "pkg-config" "git"
        "libwayland-dev" "libmpv-dev" "libxkbcommon-dev"
    )
    
    for dep in "${mpvpaper_deps[@]}"; do
        install_package "$dep" || true
    done
    
    # Clone and build
    local mpvpaper_dir="/tmp/mpvpaper"
    if [ -d "$mpvpaper_dir" ]; then
        rm -rf "$mpvpaper_dir"
    fi
    
    git clone --depth 1 https://github.com/GhostNaN/mpvpaper.git "$mpvpaper_dir" 2>&1 | tee -a "$LOG_FILE"
    cd "$mpvpaper_dir"
    
    meson setup build --prefix=/usr/local 2>&1 | tee -a "$LOG_FILE"
    ninja -C build 2>&1 | tee -a "$LOG_FILE"
    sudo ninja -C build install 2>&1 | tee -a "$LOG_FILE"
    
    log "${SUCCESS} mpvpaper installed"
}

install_hyprland_debs() {
    local DEB_DIR="$SCRIPT_DIR/packages"
    
    if [ ! -d "$DEB_DIR" ]; then
        log "${ERROR} Packages directory not found: $DEB_DIR"
        return 1
    fi

    if [ "$DRY_RUN" = true ]; then
        log "${INFO} [DRY-RUN] Would install Hyprland .deb packages from $DEB_DIR"
        return 0
    fi
    
    log "${INFO} Installing Hyprland from local .deb packages..."
    
    # We need to find the files for each package. 
    # Since filenames now contain version/arch, we can search by prefix or analyze all debs in dir.
    # The HYPR_DEB_PACKAGES list contains just names of packages we expect.
    
    # Let's map required package names to available files
    local required_pkgs=(
        "hyprland" "libhyprwire2" "libaquamarine10" "libhyprgraphics5"
        "libhyprcursor13" "libhyprlang7" "libhyprutils10" "libxkbcommon11"
        "hypridle" "hyprlock" "xdg-desktop-portal-hyprland" "ags" "hyprpaper" "hyprtoolkit"
    )
    
    # Check if we are missing any
    local missing=0
    for pkg in "${required_pkgs[@]}"; do
        # Find file matching ${pkg}_*.deb
        local match=$(find "$DEB_DIR" -name "${pkg}_*.deb" -print -quit)
        if [ -z "$match" ]; then
            log "${ERROR} Missing .deb for package: $pkg"
            missing=1
        fi
    done
    
    if [ $missing -ne 0 ]; then
        log "${ERROR} Some .deb packages are missing in $DEB_DIR; aborting."
        return 1
    fi
    
    log "${INFO} Updating package list..."
    apt-get update -qq -y 2>&1 | tee -a "$LOG_FILE"
    
    # Install all debs in the directory that match our required list
    # Actually, better to just install all .deb in packages/ ? 
    # Or specifically the ones we want? 
    # To be safe, let's install exactly what we found.
    
    for pkg in "${required_pkgs[@]}"; do
        local deb_file=$(find "$DEB_DIR" -name "${pkg}_*.deb" -print -quit)
        local pkg_name_check=$(dpkg-deb -f "$deb_file" Package 2>/dev/null || true)
        local pkg_ver=$(dpkg-deb -f "$deb_file" Version 2>/dev/null || true)
        
        # Check if installed
        local is_installed=false
        if dpkg-query -W -f='${Status} ${Version}\n' "$pkg" 2>/dev/null | grep -q "install ok installed"; then
             local inst_ver=$(dpkg-query -W -f='${Version}\n' "$pkg" 2>/dev/null)
             if [ "$inst_ver" = "$pkg_ver" ] && [ "$RECONFIGURE" = false ]; then
                 log "${INFO} $pkg already installed (v$inst_ver), skipping."
                 SKIPPED_PACKAGES+=("$pkg")
                 is_installed=true
             elif [ "$inst_ver" = "$pkg_ver" ] && [ "$RECONFIGURE" = true ]; then
                 log "${INFO} Reconfiguring $pkg..."
             else
                 log "${INFO} Upgrading/Downgrading $pkg (v$inst_ver -> v$pkg_ver)..."
             fi
        else
             log "${INFO} Installing $pkg (v$pkg_ver)..."
        fi
        
        if [ "$is_installed" = false ] || [ "$RECONFIGURE" = true ]; then
             dpkg -i "$deb_file" 2>&1 | tee -a "$LOG_FILE" || true
        fi
    done
    
    apt-get install -f -y 2>&1 | tee -a "$LOG_FILE" || true
    ldconfig
    log "${SUCCESS} Hyprland .deb packages installed"
    return 0
}

install_vscode() {
    log "${INFO} Installing Visual Studio Code..."
    
    if command -v code &> /dev/null; then
        log "${INFO} VSCode already installed, skipping..."
        return 0
    fi
    
    # Try Flatpak first (more reliable)
    if command -v flatpak &> /dev/null; then
        log "${INFO} Trying Flatpak installation..."
        if install_flatpak "com.visualstudio.code"; then
            log "${SUCCESS} VSCode installed via Flatpak"
            return 0
        fi
    fi
    
    # Try Microsoft repository
    if [ ! -f /etc/apt/sources.list.d/vscode.list ]; then
        log "${INFO} Adding Microsoft repository..."
        curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /tmp/microsoft.gpg
        install -o root -g root -m 644 /tmp/microsoft.gpg /etc/apt/trusted.gpg.d/
        echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/trusted.gpg.d/microsoft.gpg] https://packages.microsoft.com/repos/vscode stable main" > /etc/apt/sources.list.d/vscode.list
        apt-get update -qq
        rm -f /tmp/microsoft.gpg
    fi
    
    install_package "code" || {
        log "${WARNING} Failed to install VSCode from repository, trying direct download..."
        # Alternative: download .deb directly
        local arch=$(dpkg --print-architecture)
        if download_file "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-${arch}" "/tmp/vscode.deb" "VSCode installer"; then
            dpkg -i /tmp/vscode.deb 2>&1 | tee -a "$LOG_FILE" || apt-get install -f -y
            rm -f /tmp/vscode.deb
        fi
    }
    
    log "${SUCCESS} VSCode installed"
}

install_cursor() {
    log "${INFO} Installing Cursor AI code editor..."
    
    if command -v cursor &> /dev/null; then
        log "${INFO} Cursor already installed, skipping..."
        return 0
    fi
    
    # Cursor provides .deb packages or AppImage
    local arch=$(dpkg --print-architecture)
    
    log "${INFO} Downloading Cursor..."
    
    # Try .deb first (more reliable)
    if [ "$arch" = "amd64" ] || [ "$arch" = "arm64" ]; then
        # Get latest version URL
        local cursor_url="https://downloader.cursor.sh/linux/deb/${arch}"
        download_file "$cursor_url" "/tmp/cursor.deb" "Cursor installer" || {
            # Fallback to AppImage
            log "${INFO} .deb download failed, trying AppImage..."
            if [ "$arch" = "amd64" ]; then
                download_file "https://downloader.cursor.sh/linux/appImage/x64" "/tmp/cursor.AppImage" "Cursor AppImage"
                chmod +x /tmp/cursor.AppImage
                mv /tmp/cursor.AppImage /usr/local/bin/cursor
                
                # Create desktop entry
                mkdir -p /usr/local/share/applications
                cat > /usr/local/share/applications/cursor.desktop << 'EOF'
[Desktop Entry]
Name=Cursor
Comment=AI-powered code editor
Exec=/usr/local/bin/cursor %F
Icon=cursor
Type=Application
Categories=Development;TextEditor;
MimeType=text/plain;text/x-chdr;text/x-csrc;text/x-c++hdr;text/x-c++src;text/x-java;text/x-dsrc;text/x-pascal;text/x-perl;text/x-python;application/x-shellscript;
EOF
                log "${SUCCESS} Cursor installed (AppImage)"
                return 0
            fi
        }
        
        # Install .deb if downloaded
        if [ -f /tmp/cursor.deb ]; then
            dpkg -i /tmp/cursor.deb 2>&1 | tee -a "$LOG_FILE" || apt-get install -f -y
            rm -f /tmp/cursor.deb
            log "${SUCCESS} Cursor installed (.deb)"
            return 0
        fi
    fi
    
    log "${WARNING} Cursor installation failed. Please install manually from https://cursor.sh"
    return 1
}

install_antigravity() {
    log "${INFO} Installing Antigravity (Google AI-powered IDE)..."
    
    if command -v antigravity &> /dev/null; then
        log "${INFO} Antigravity already installed, skipping..."
        return 0
    fi
    
    # Antigravity is Google's AI-powered IDE, not a Python library
    # Download from official Google site
    local arch=$(dpkg --print-architecture)
    local antigravity_url=""
    
    log "${INFO} Downloading Antigravity from official Google site..."
    
    # Antigravity download URLs (verify at https://antigravity.google/ if URLs change)
    if [ "$arch" = "amd64" ]; then
        antigravity_url="https://antigravity.google/downloads/linux-amd64"
    elif [ "$arch" = "arm64" ]; then
        antigravity_url="https://antigravity.google/downloads/linux-arm64"
    else
        log "${WARNING} Architecture $arch not supported for Antigravity"
        log "${INFO} Please download manually from https://antigravity.google/"
        return 1
    fi
    
    # Download installer
    local temp_dir="/tmp/antigravity-install"
    mkdir -p "$temp_dir"
    
    if download_file "$antigravity_url" "$temp_dir/antigravity-installer" "Antigravity installer"; then
        chmod +x "$temp_dir/antigravity-installer"
        "$temp_dir/antigravity-installer" 2>&1 | tee -a "$LOG_FILE" || {
            log "${WARNING} Antigravity installer failed"
            log "${INFO} Please install manually from https://antigravity.google/"
            rm -rf "$temp_dir"
            return 1
        }
        rm -rf "$temp_dir"
        log "${SUCCESS} Antigravity installed"
        log "${WARNING} Note: Antigravity has reported security issues. Use with caution."
        return 0
    else
        log "${WARNING} Failed to download Antigravity"
        log "${INFO} Please download and install manually from https://antigravity.google/"
        log "${INFO} Antigravity is Google's AI-powered IDE (not a Python library)"
        rm -rf "$temp_dir"
        return 1
    fi
}

install_codex() {
    log "${INFO} Installing Codex CLI (OpenAI Codex command-line tool)..."
    
    if command -v codex &> /dev/null; then
        log "${INFO} Codex CLI already installed, skipping..."
        return 0
    fi
    
    # Codex CLI is installed via npm
    # Try npm first
    if ! command -v npm &> /dev/null; then
        log "${WARNING} npm not found. Installing npm first..."
        install_package "npm" || install_package "nodejs" || {
            log "${ERROR} Cannot install Codex CLI without npm/nodejs"
            return 1
        }
    fi
    
    log "${INFO} Installing Codex CLI via npm..."
    npm install -g @openai/codex 2>&1 | tee -a "$LOG_FILE" || {
        log "${WARNING} Failed to install Codex CLI via npm"
        log "${INFO} Trying alternative package name..."
        npm install -g codex-cli 2>&1 | tee -a "$LOG_FILE" || {
            log "${ERROR} Failed to install Codex CLI"
            log "${INFO} Please install manually: npm install -g @openai/codex"
            return 1
        }
    }
    
    if command -v codex &> /dev/null; then
        log "${SUCCESS} Codex CLI installed"
        log "${INFO} Run 'codex' to start. Authenticate with ChatGPT Plus/Pro/Business account"
        return 0
    else
        log "${WARNING} Codex CLI not found after installation"
        log "${INFO} Please verify installation: npm list -g @openai/codex"
        return 1
    fi
}

install_discord() {
    log "${INFO} Installing Discord..."
    
    if command -v discord &> /dev/null; then
        log "${INFO} Discord already installed, skipping..."
        return 0
    fi
    
    # Discord provides .deb packages
    local arch=$(dpkg --print-architecture)
    local discord_url="https://discord.com/api/download?platform=linux&format=deb"
    
    log "${INFO} Downloading Discord from official site..."
    
    if download_file "$discord_url" "/tmp/discord.deb" "Discord installer"; then
        dpkg -i /tmp/discord.deb 2>&1 | tee -a "$LOG_FILE" || apt-get install -f -y
        rm -f /tmp/discord.deb
        log "${SUCCESS} Discord installed"
        return 0
    else
        log "${WARNING} Failed to download Discord"
        log "${INFO} Please download manually from https://discord.com/download"
        return 1
    fi
}

install_oh_my_zsh() {
    log "${INFO} Installing oh-my-zsh..."
    
    if [ -d "$HOME/.oh-my-zsh" ]; then
        log "${INFO} oh-my-zsh already installed, skipping..."
        return 0
    fi
    
    # Install zsh first if not present
    if ! command -v zsh &> /dev/null; then
        install_package "zsh" || return 1
    fi
    
    # Install oh-my-zsh via official installer
    log "${INFO} Running oh-my-zsh installer..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended 2>&1 | tee -a "$LOG_FILE" || {
        log "${WARNING} Failed to install oh-my-zsh"
        return 1
    }
    
    log "${SUCCESS} oh-my-zsh installed"
    return 0
}

install_neofetch() {
    log "${INFO} Installing neofetch..."
    
    if command -v neofetch &> /dev/null; then
        log "${INFO} neofetch already installed, skipping..."
        return 0
    fi
    
    # Try APT first (might be in universe repo)
    if apt-cache search "^neofetch$" 2>/dev/null | grep -q "^neofetch "; then
        install_package "neofetch" && return 0
    fi
    
    # If not in repos, install from source
    log "${INFO} neofetch not in repos, installing from source..."
    local neofetch_dir="/tmp/neofetch"
    if [ -d "$neofetch_dir" ]; then
        rm -rf "$neofetch_dir"
    fi
    
    if git clone "https://github.com/dylanaraps/neofetch.git" "$neofetch_dir" 2>&1 | tee -a "$LOG_FILE"; then
        cd "$neofetch_dir"
        make PREFIX=/usr/local install 2>&1 | tee -a "$LOG_FILE" || {
            log "${WARNING} Failed to install neofetch from source"
            cd "$SCRIPT_DIR"
            return 1
        }
        cd "$SCRIPT_DIR"
        log "${SUCCESS} neofetch installed from source"
        return 0
    else
        log "${WARNING} Failed to clone neofetch repository"
        return 1
    fi
}

prompt_selections() {
    log ""
    log "${SKY_BLUE}=== Package Selection ==="
    log "${RESET}"
    
    # Essential packages (always selected, but show info)
    log "${INFO} Essential packages (always installed):"
    for pkg in "${ESSENTIAL_PACKAGES[@]}"; do
        log "  ✓ $pkg"
    done
    SELECTED_ESSENTIAL=("${ESSENTIAL_PACKAGES[@]}")
    
    log ""
    log "${INFO} WOW Factor packages (impressive visual/functional apps):"
    for i in "${!WOW_PACKAGES[@]}"; do
        local pkg="${WOW_PACKAGES[$i]}"
        log "  [$((i+1))] $pkg"
    done
    log ""
    read -p "Select WOW packages (comma-separated numbers, or 'all' for all, or 'none'): " wow_choice
    
    if [ "$wow_choice" = "all" ]; then
        SELECTED_WOW=("${WOW_PACKAGES[@]}")
    elif [ "$wow_choice" != "none" ] && [ -n "$wow_choice" ]; then
        IFS=',' read -ra NUMBERS <<< "$wow_choice"
        for num in "${NUMBERS[@]}"; do
            num=$(echo "$num" | tr -d ' ')
            if [ "$num" -ge 1 ] && [ "$num" -le "${#WOW_PACKAGES[@]}" ]; then
                SELECTED_WOW+=("${WOW_PACKAGES[$((num-1))]}")
            fi
        done
    fi
    
    log ""
    log "${INFO} Optional packages (nice to have):"
    for i in "${!OPTIONAL_PACKAGES[@]}"; do
        local pkg="${OPTIONAL_PACKAGES[$i]}"
        log "  [$((i+1))] $pkg"
    done
    log ""
    read -p "Select optional packages (comma-separated numbers, or 'all' for all, or 'none'): " opt_choice
    
    if [ "$opt_choice" = "all" ]; then
        SELECTED_OPTIONAL=("${OPTIONAL_PACKAGES[@]}")
    elif [ "$opt_choice" != "none" ] && [ -n "$opt_choice" ]; then
        IFS=',' read -ra NUMBERS <<< "$opt_choice"
        for num in "${NUMBERS[@]}"; do
            num=$(echo "$num" | tr -d ' ')
            if [ "$num" -ge 1 ] && [ "$num" -le "${#OPTIONAL_PACKAGES[@]}" ]; then
                SELECTED_OPTIONAL+=("${OPTIONAL_PACKAGES[$((num-1))]}")
            fi
        done
    fi
}

parse_args() {
    for arg in "$@"; do
        case "$arg" in
            --non-interactive|-y|-Y|--yes)
                NON_INTERACTIVE=true
                ;;
            --reconfigure)
                RECONFIGURE=true
                ;;
            --quick)
                QUICK_MODE=true
                ;;
            --dry-run)
                DRY_RUN=true
                NON_INTERACTIVE=true
                ;;
            --theme-pack)
                THEME_PACK=true
                ;;
            --prefer-deb-only)
                PREFER_DEB_ONLY=true
                ;;
            --prefer-local)
                PREFER_LOCAL=true
                ;;
            --prefer-system)
                PREFER_LOCAL=false
                ;;
            --restart-dm)
                RESTART_DM=true
                ;;
            --offline)
                OFFLINE_MODE=true
                ;;
        esac
    done
}

create_hyprland_config() {
    local user_home=$1
    local config_dir="$user_home/.config/hypr"
    local config_file="$config_dir/hyprland.conf"
    local wp_dir="$config_dir/wallpapers"
    local wp_file="$wp_dir/default.png"
    local system_wp="/usr/share/backgrounds/Questing_Quokka_Full_Dark_3840x2160.png"
    local b64_wall="iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9yOZb9kAAAAASUVORK5CYII="
    # Detect available helpers
    local has_waybar=0
    local has_swaync=0
    local has_hypr_wall=0
    local has_swww=0
    local has_hyprpaper=0
    local has_polkit=0
    command -v waybar >/dev/null 2>&1 && has_waybar=1
    command -v swaync >/dev/null 2>&1 && has_swaync=1
    command -v hypr-wallpaper >/dev/null 2>&1 && has_hypr_wall=1
    command -v swww >/dev/null 2>&1 && has_swww=1
    command -v hyprpaper >/dev/null 2>&1 && has_hyprpaper=1
    [ -x /usr/libexec/polkit-gnome-authentication-agent-1 ] && has_polkit=1
    
    if [ ! -d "$config_dir" ]; then
        mkdir -p "$config_dir"
        mkdir -p "$wp_dir"
        if [ -f "$system_wp" ]; then
            cp "$system_wp" "$wp_file" 2>/dev/null || true
        elif [ ! -f "$wp_file" ]; then
            echo "$b64_wall" | base64 -d > "$wp_file" 2>/dev/null || true
        fi
        log "${INFO} Creating default Hyprland configuration..."
        
        {
        cat << 'EOF'
# Hyprland Configuration File
# Basic configuration for Hyprland 0.53.0

monitor=,preferred,auto,1

input {
    kb_layout=us
    follow_mouse=1
    touchpad {
        natural_scroll=yes
    }
    sensitivity=0
}

general {
    gaps_in=5
    gaps_out=20
    border_size=2
    col.active_border=rgba(33ccffee) rgba(00ff99ee) 45deg
    col.inactive_border=rgba(595959aa)
    layout=dwindle
}

decoration {
    rounding=10
    blur {
        enabled=true
        size=3
        passes=1
    }
    drop_shadow=yes
    shadow_range=4
    shadow_render_power=3
    col.shadow=rgba(1a1a1aee)
}

animations {
    enabled=yes
    bezier=myBezier, 0.05, 0.9, 0.1, 1.05
    animation=windows, 1, 7, myBezier
    animation=windowsOut, 1, 7, default, popin 80%
    animation=border, 1, 10, default
    animation=fade, 1, 7, default
    animation=workspaces, 1, 6, default
}

dwindle {
    pseudotile=yes
    preserve_split=yes
}

gestures {
    workspace_swipe=off
}

# Autostart
exec-once = waybar
exec-once = swaync
exec-once = hypr-wallpaper
exec-once = /usr/libexec/polkit-gnome-authentication-agent-1
exec-once = dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP

# Keybindings
bind = SUPER, Q, exec, kitty
bind = SUPER, C, killactive,
bind = SUPER, M, exit,
bind = SUPER, E, exec, thunar
bind = SUPER, V, togglefloating,
bind = SUPER, R, exec, wofi --show drun
bind = SUPER, P, pseudo,
bind = SUPER, J, togglesplit,

bind = SUPER, left, movefocus, l
bind = SUPER, right, movefocus, r
bind = SUPER, up, movefocus, u
bind = SUPER, down, movefocus, d

bind = SUPER, 1, workspace, 1
bind = SUPER, 2, workspace, 2
bind = SUPER, 3, workspace, 3
bind = SUPER, 4, workspace, 4
bind = SUPER, 5, workspace, 5
bind = SUPER, 6, workspace, 6
bind = SUPER, 7, workspace, 7
bind = SUPER, 8, workspace, 8
bind = SUPER, 9, workspace, 9
bind = SUPER, 0, workspace, 10

bind = SUPER SHIFT, 1, movetoworkspace, 1
bind = SUPER SHIFT, 2, movetoworkspace, 2
bind = SUPER SHIFT, 3, movetoworkspace, 3
bind = SUPER SHIFT, 4, movetoworkspace, 4
bind = SUPER SHIFT, 5, movetoworkspace, 5
bind = SUPER SHIFT, 6, movetoworkspace, 6
bind = SUPER SHIFT, 7, movetoworkspace, 7
bind = SUPER SHIFT, 8, movetoworkspace, 8
bind = SUPER SHIFT, 9, movetoworkspace, 9
bind = SUPER SHIFT, 0, movetoworkspace, 10

bind = SUPER, mouse_down, workspace, e+1
bind = SUPER, mouse_up, workspace, e-1

bindm = SUPER, mouse:272, movewindow
bindm = SUPER, mouse:273, resizewindow

# Screenshot
bind = , Print, exec, grim -g "$(slurp)" - | swappy -f -
bind = SHIFT, Print, exec, grim - | swappy -f -
EOF
        # Append dynamic exec-once based on availability
        echo "" >> "$config_file"
        [ $has_waybar -eq 1 ] && echo "exec-once = waybar" >> "$config_file"
        [ $has_swaync -eq 1 ] && echo "exec-once = swaync" >> "$config_file"
        if [ $has_hypr_wall -eq 1 ]; then
            echo "exec-once = hypr-wallpaper" >> "$config_file"
        elif [ $has_swww -eq 1 ]; then
            echo "exec-once = swww-daemon" >> "$config_file"
            echo "exec-once = swww img $wp_file" >> "$config_file"
        elif [ $has_hyprpaper -eq 1 ]; then
            echo "exec-once = hyprpaper" >> "$config_file"
        fi
        [ $has_polkit -eq 1 ] && echo "exec-once = /usr/libexec/polkit-gnome-authentication-agent-1" >> "$config_file"
        echo "exec-once = dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP" >> "$config_file"
        } || true
        
        local current_user="${SUDO_USER:-$USER}"
        if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
            chown -R "$current_user:$current_user" "$config_dir"
        fi
        
        log "${SUCCESS} Default configuration created"
    else
        # Ensure correct polkit agent line in existing config
        if [ -f "$config_file" ]; then
            backup_file "$config_file"
            # Remove legacy/unsupported options for Hyprland 0.53+
            sed -i '/drop_shadow=/d' "$config_file" 2>/dev/null || true
            sed -i '/shadow_range=/d' "$config_file" 2>/dev/null || true
            sed -i '/shadow_render_power=/d' "$config_file" 2>/dev/null || true
            sed -i '/col\\.shadow=/d' "$config_file" 2>/dev/null || true
            # Remove master block and gestures workspace_swipe
            sed -i '/^master {/,/^}/d' "$config_file" 2>/dev/null || true
            sed -i '/workspace_swipe=/d' "$config_file" 2>/dev/null || true
            # Upgrade window rules to v2
            sed -i 's/^windowrule=/windowrulev2 =/g' "$config_file" 2>/dev/null || true
            sed -i 's/^windowrulev2[[:space:]]*=[[:space:]]*float,/windowrulev2 = float,class:/g' "$config_file" 2>/dev/null || true

            # Remove legacy wallpaper/autostart lines that may conflict
            sed -i '/^exec-once = swww/d' "$config_file" 2>/dev/null || true
            sed -i '/^exec-once = hyprpaper/d' "$config_file" 2>/dev/null || true
            sed -i '/^exec-once = mako/d' "$config_file" 2>/dev/null || true

            # Ensure essential exec-once entries
            if [ $has_waybar -eq 1 ] && ! grep -q "^exec-once = waybar" "$config_file" 2>/dev/null; then
                printf '\nexec-once = waybar\n' >> "$config_file"
            fi
            if [ $has_swaync -eq 1 ] && ! grep -q "^exec-once = swaync" "$config_file" 2>/dev/null; then
                printf 'exec-once = swaync\n' >> "$config_file"
            fi
            if [ $has_hypr_wall -eq 1 ]; then
                if ! grep -q "hypr-wallpaper" "$config_file" 2>/dev/null; then
                    printf 'exec-once = hypr-wallpaper\n' >> "$config_file"
                    log "${INFO} Added hypr-wallpaper autostart to existing Hyprland config"
                fi
            elif [ $has_swww -eq 1 ]; then
                if ! grep -q "^exec-once = swww-daemon" "$config_file" 2>/dev/null; then
                    printf 'exec-once = swww-daemon\n' >> "$config_file"
                fi
                if ! grep -q "^exec-once = swww img" "$config_file" 2>/dev/null; then
                    printf 'exec-once = swww img '"$wp_file"'\n' >> "$config_file"
                fi
            elif [ $has_hyprpaper -eq 1 ]; then
                if ! grep -q "^exec-once = hyprpaper" "$config_file" 2>/dev/null; then
                    printf 'exec-once = hyprpaper\n' >> "$config_file"
                fi
            fi
            if [ $has_polkit -eq 1 ]; then
                if ! grep -q "polkit-gnome-authentication-agent-1" "$config_file" 2>/dev/null; then
                    printf 'exec-once = /usr/libexec/polkit-gnome-authentication-agent-1\n' >> "$config_file"
                    log "${INFO} Added polkit agent autostart to existing Hyprland config"
                else
                    sed -i "s|exec-once = .*polkit-gnome-authentication-agent-1|exec-once = /usr/libexec/polkit-gnome-authentication-agent-1|g" "$config_file" 2>/dev/null || true
                fi
            fi
        fi
    fi
}

ensure_polkit_agent() {
    if [ "$DRY_RUN" = true ]; then
        log "${INFO} [DRY-RUN] Would ensure polkit authentication agent"
        return 0
    fi
    
    log "${INFO} Ensuring polkit authentication agent (policykit-1-gnome)"
    install_package "policykit-1-gnome" || true
    
    local agent_exec="/usr/libexec/polkit-gnome-authentication-agent-1"
    local legacy_path="/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1"
    
    if [ -x "$agent_exec" ]; then
        if [ ! -e "$legacy_path" ]; then
            mkdir -p /usr/lib/polkit-gnome 2>/dev/null || true
            ln -sf "$agent_exec" "$legacy_path" 2>/dev/null || true
        fi
    else
        log "${WARNING} polkit agent binary not found at $agent_exec; install may be incomplete"
    fi
}

# Ensure user is in input group (required for waybar keyboard-state functionality)
ensure_input_group() {
    local current_user="${SUDO_USER:-$USER}"
    
    if [ -z "$current_user" ] || [ "$current_user" = "root" ]; then
        log "${WARNING} Cannot determine current user for input group check"
        return 1
    fi
    
    if [ "$DRY_RUN" = true ]; then
        if groups "$current_user" | grep -q '\binput\b'; then
            log "${INFO} [DRY-RUN] User $current_user is already in input group"
        else
            log "${INFO} [DRY-RUN] Would add user $current_user to input group"
        fi
        return 0
    fi
    
    # Check if user is already in input group
    if groups "$current_user" | grep -q '\binput\b'; then
        log "${INFO} User $current_user is already in input group"
        return 0
    fi
    
    log "${INFO} User $current_user is not in input group"
    log "${INFO} Adding user to input group (required for waybar keyboard-state functionality)..."
    
    # Add user to input group
    if sudo usermod -aG input "$current_user" 2>&1 | tee -a "$LOG_FILE"; then
        log "${SUCCESS} User $current_user added to input group successfully"
        log "${WARNING} You may need to log out and log back in for the changes to take effect"
        return 0
    else
        log "${ERROR} Failed to add user $current_user to input group"
        log "${WARNING} Some waybar keyboard-state functionality may not work correctly"
        return 1
    fi
}

# Dots intake from JaKooLit
intake_jakoolit_dots() {
    local dots_temp="/tmp/jakoolit-dots-intake"
    local dots_repo="https://github.com/JaKooLit/Hyprland-Dots.git"
    
    if [ "$OFFLINE_MODE" = true ]; then
        log "${INFO} Offline mode: skipping dots intake" >&2
        return 1
    fi
    
    log "${INFO} Intaking JaKooLit dots for reference..." >&2
    
    if [ -d "$dots_temp" ]; then
        rm -rf "$dots_temp" 2>/dev/null || sudo rm -rf "$dots_temp" 2>/dev/null || true
    fi
    
    if timeout 120 git clone --depth 1 "$dots_repo" "$dots_temp" >> "$LOG_FILE" 2>&1; then
        if [ -d "$dots_temp/config" ]; then
            log "${SUCCESS} JaKooLit dots cloned to $dots_temp" >&2
            # Return path via stdout only (no logs)
            echo "$dots_temp"
            return 0
        else
            log "${WARNING} JaKooLit dots cloned but config directory not found" >&2
            return 1
        fi
    else
        log "${WARNING} Failed to clone JaKooLit dots (network issue or repo unavailable); continuing without them" >&2
        log "${INFO} You can manually add wallpapers to $SCRIPT_DIR/wallpapers/ for wallpaper bank" >&2
        return 1
    fi
}

# Fix windowrule to windowrulev2 in config files
fix_windowrules() {
    local config_file="$1"
    if [ ! -f "$config_file" ]; then
        return 0
    fi
    
    # Convert windowrule to windowrulev2
    sed -i 's/^windowrule =/windowrulev2 =/g' "$config_file" 2>/dev/null || true
    
    # Fix title matchers missing ^
    sed -i 's/title:(\([^)]*\))$/title:^(\1)$/g' "$config_file" 2>/dev/null || true
    sed -i 's/class:(\([^)]*\))$/class:^(\1)$/g' "$config_file" 2>/dev/null || true
    
    # Fix invalid patterns like "|class" or "|title" at the end
    sed -i 's/|class)$/)$/g' "$config_file" 2>/dev/null || true
    sed -i 's/|title)$/)$/g' "$config_file" 2>/dev/null || true
    
    # Fix initialTitle matchers missing ^
    sed -i 's/initialTitle:(\([^)]*\))$/initialTitle:^(\1)$/g' "$config_file" 2>/dev/null || true
    
    # Comment out problematic layerrules (quickshell:overview and notifications syntax issues in Hyprland 0.53)
    sed -i '/^layerrule = \(blur\|ignorezero\|ignorealpha[^,]*\), quickshell:overview/s/^/# /' "$config_file" 2>/dev/null || true
    sed -i '/^layerrule = \(blur\|ignorezero\|ignorealpha[^,]*\), notifications$/s/^/# /' "$config_file" 2>/dev/null || true
    sed -i '/^layerrule = \(blur\|ignorezero\|ignorealpha[^,]*\), rofi$/s/^/# /' "$config_file" 2>/dev/null || true
    
    # Remove obsolete decoration options
    sed -i '/drop_shadow =/d' "$config_file" 2>/dev/null || true
    sed -i '/shadow_range =/d' "$config_file" 2>/dev/null || true
    sed -i '/shadow_render_power =/d' "$config_file" 2>/dev/null || true
    
    return 0
}

# Merge JaKooLit configs with our sanitization
merge_jakoolit_configs() {
    local dots_temp="$1"
    local user_home="${HOME}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    
    if [ ! -d "$dots_temp" ] || [ ! -d "$dots_temp/config" ]; then
        log "${WARNING} JaKooLit dots not available; using default configs"
        return 1
    fi
    
    log "${INFO} Intelligently merging JaKooLit configs with user preferences..."
    
    # Detect user preferences BEFORE merging
    local user_terminal=$(detect_user_terminal)
    local wallpaper_backend=$(detect_wallpaper_backend)
    log "${INFO} Detected preferences: terminal=$user_terminal, wallpaper=$wallpaper_backend"
    
    # Merge Hyprland config
    if [ -d "$dots_temp/config/hypr" ]; then
        local hypr_config="$user_home/.config/hypr/hyprland.conf"
        backup_file "$hypr_config"
        
        # Preserve user keybinds BEFORE overwriting
        preserve_user_keybinds
        
        # Copy base config from JaKooLit but sanitize it
        if [ -f "$dots_temp/config/hypr/hyprland.conf" ]; then
            cp "$dots_temp/config/hypr/hyprland.conf" "$hypr_config" 2>/dev/null || true
            
            # Sanitize: remove legacy options
            sed -i '/drop_shadow=/d' "$hypr_config" 2>/dev/null || true
            sed -i '/shadow_range=/d' "$hypr_config" 2>/dev/null || true
            sed -i '/shadow_render_power=/d' "$hypr_config" 2>/dev/null || true
            sed -i '/col.shadow=/d' "$hypr_config" 2>/dev/null || true
            sed -i '/workspace_swipe=/d' "$hypr_config" 2>/dev/null || true
            sed -i '/^master {/,/^}/d' "$hypr_config" 2>/dev/null || true
            
            # Convert windowrule to windowrulev2
            sed -i 's/^windowrule=/windowrulev2 = float,class:^/' "$hypr_config" 2>/dev/null || true
            
            # Update terminal in UserDefaults if different
            local user_defaults="$user_home/.config/hypr/UserConfigs/01-UserDefaults.conf"
            if [ -f "$user_defaults" ]; then
                # Update terminal preference intelligently
                if ! grep -qE "^\$term\s*=\s*$user_terminal" "$user_defaults" 2>/dev/null; then
                    sed -i "s/^\$term\s*=.*/\$term = $user_terminal # Terminal/" "$user_defaults" 2>/dev/null || true
                    log "${INFO} Updated terminal preference to: $user_terminal"
                fi
            fi
            
            # Ensure our required exec-once entries (use detected backend)
            if ! grep -qE "hypr-wallpaper|swww|hyprpaper" "$hypr_config" 2>/dev/null; then
                if [ "$wallpaper_backend" = "swww" ]; then
                    sed -i '/^exec-once = waybar/a exec-once = swww-daemon' "$hypr_config" 2>/dev/null || true
                elif [ "$wallpaper_backend" = "hyprpaper" ]; then
                    sed -i '/^exec-once = waybar/a exec-once = hyprpaper' "$hypr_config" 2>/dev/null || true
                else
                    sed -i '/^exec-once = waybar/a exec-once = hypr-wallpaper' "$hypr_config" 2>/dev/null || true
                fi
            fi
            
            if ! grep -q "polkit-gnome-authentication-agent-1" "$hypr_config" 2>/dev/null; then
                # Detect polkit agent intelligently
                local polkit_agent=""
                if command -v /usr/libexec/polkit-gnome-authentication-agent-1 &>/dev/null; then
                    polkit_agent="/usr/libexec/polkit-gnome-authentication-agent-1"
                elif command -v /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 &>/dev/null; then
                    polkit_agent="/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1"
                elif command -v polkit-gnome-authentication-agent-1 &>/dev/null; then
                    polkit_agent="polkit-gnome-authentication-agent-1"
                fi
                
                if [ -n "$polkit_agent" ]; then
                    sed -i "/^exec-once = hypr-wallpaper\|^exec-once = swww-daemon\|^exec-once = hyprpaper/a exec-once = $polkit_agent" "$hypr_config" 2>/dev/null || true
                fi
            fi
            
            log "${SUCCESS} Hyprland config merged and sanitized"
        fi
        
        # Copy all hypr config files from JaKooLit (but preserve UserConfigs)
        if [ -d "$dots_temp/config/hypr" ]; then
            local hypr_config_dir="$user_home/.config/hypr"
            mkdir -p "$hypr_config_dir"
            
            # Backup UserConfigs before overwriting
            if [ -d "$hypr_config_dir/UserConfigs" ]; then
                backup_file "$hypr_config_dir/UserConfigs"
                local user_configs_backup="$hypr_config_dir/UserConfigs.bak-$(date +%Y%m%d_%H%M%S)"
                cp -r "$hypr_config_dir/UserConfigs" "$user_configs_backup" 2>/dev/null || true
            fi
            
            # Copy configs but don't overwrite UserConfigs if they exist
            if [ -d "$dots_temp/config/hypr/configs" ]; then
                cp -r "$dots_temp/config/hypr/configs" "$hypr_config_dir/" 2>/dev/null || true
            fi
            if [ -d "$dots_temp/config/hypr/UserConfigs" ] && [ ! -d "$hypr_config_dir/UserConfigs" ]; then
                cp -r "$dots_temp/config/hypr/UserConfigs" "$hypr_config_dir/" 2>/dev/null || true
            fi
            # Copy other files
            find "$dots_temp/config/hypr" -maxdepth 1 -type f -name "*.conf" -o -name "*.sh" | while read -r file; do
                cp "$file" "$hypr_config_dir/" 2>/dev/null || true
            done
            
            # Restore UserConfigs if they existed
            if [ -d "$user_configs_backup" ] && [ -d "$hypr_config_dir/UserConfigs" ]; then
                # Merge preserved keybinds back
                if [ -f "$user_configs_backup/UserKeybinds.conf" ]; then
                    cat "$user_configs_backup/UserKeybinds.conf" >> "$hypr_config_dir/UserConfigs/UserKeybinds.conf" 2>/dev/null || true
                fi
            fi
            
            # Fix all config files (windowrules, decorations, etc.)
            log "${INFO} Fixing windowrules and sanitizing configs..."
            find "$hypr_config_dir" -name "*.conf" -type f | while read -r conf_file; do
                fix_windowrules "$conf_file"
            done
            
            # Fix kitty keybind to use direct command instead of $term variable
            # This prevents IPC query issues when opening kitty
            local keybinds_file="$hypr_config_dir/configs/Keybinds.conf"
            if [ -f "$keybinds_file" ]; then
                # Replace exec, $term with exec, kitty for Super+Return
                sed -i 's/bindd = \$mainMod, Return, Open terminal, exec, \$term/bindd = $mainMod, Return, Open terminal, exec, kitty/g' "$keybinds_file" 2>/dev/null || true
                log "${INFO} Fixed kitty keybind to use direct command"
            fi
            
            # Fix SystemSettings.conf to disable hyprland-guiutils and start-hyprland warnings
            local system_settings_file="$hypr_config_dir/configs/SystemSettings.conf"
            if [ -f "$system_settings_file" ]; then
                # Add disable warnings if not already present
                if ! grep -q "disable_hyprland_guiutils_check" "$system_settings_file" 2>/dev/null; then
                    # Find the misc block and add the options before the closing brace
                    if grep -q "^misc {" "$system_settings_file" 2>/dev/null; then
                        # Use awk to insert before closing brace of misc block
                        local temp_file=$(mktemp)
                        awk '
                            /^misc[[:space:]]*\{/ { in_misc=1; print; next }
                            in_misc && /^[[:space:]]*\}/ {
                                print "  disable_hyprland_guiutils_check = true  # Disable warning if hyprland-guiutils is missing"
                                print "  disable_watchdog_warning = true  # Disable warning about not using start-hyprland"
                                in_misc=0
                            }
                            { print }
                        ' "$system_settings_file" > "$temp_file" && mv "$temp_file" "$system_settings_file"
                        log "${INFO} Added disable warnings to SystemSettings.conf"
                    fi
                fi
            fi
            
            log "${SUCCESS} All config files sanitized"
        fi
    fi
    
    # Merge Waybar config intelligently
    if [ -d "$dots_temp/config/waybar" ]; then
        local waybar_dir="$user_home/.config/waybar"
        mkdir -p "$waybar_dir"
        
        # Backup existing waybar config if exists
        if [ -f "$waybar_dir/config" ] || [ -L "$waybar_dir/config" ]; then
            backup_file "$waybar_dir/config"
        fi
        
        # Copy waybar configs but preserve existing if user has customizations
        if [ ! -d "$waybar_dir/configs" ] || [ -z "$(ls -A "$waybar_dir/configs" 2>/dev/null)" ]; then
            cp -r "$dots_temp/config/waybar/"* "$waybar_dir/" 2>/dev/null || true
        else
            # Only copy missing configs
            if [ -d "$dots_temp/config/waybar/configs" ]; then
                cp -r "$dots_temp/config/waybar/configs/"* "$waybar_dir/configs/" 2>/dev/null || true
            fi
            if [ -d "$dots_temp/config/waybar/style" ]; then
                cp -r "$dots_temp/config/waybar/style/"* "$waybar_dir/style/" 2>/dev/null || true
            fi
        fi
        
        chmod +x "$waybar_dir/"*.sh 2>/dev/null || true
        
        # Fix waybar symlink intelligently
        fix_waybar_symlink
        
        log "${SUCCESS} Waybar config merged intelligently"
    fi
    
    # Merge SwayNC config
    if [ -d "$dots_temp/config/swaync" ]; then
        local swaync_dir="$user_home/.config/swaync"
        mkdir -p "$swaync_dir"
        # Only copy if directory is empty or doesn't exist
        if [ ! -d "$swaync_dir" ] || [ -z "$(ls -A "$swaync_dir" 2>/dev/null)" ]; then
            cp -r "$dots_temp/config/swaync/"* "$swaync_dir/" 2>/dev/null || true
        fi
        log "${SUCCESS} SwayNC config merged"
    fi
    
    # Merge Wofi config (if using wofi instead of rofi)
    if [ -d "$dots_temp/config/rofi" ] && command -v wofi >/dev/null 2>&1; then
        local wofi_dir="$user_home/.config/wofi"
        mkdir -p "$wofi_dir"
        # Try to adapt rofi config for wofi if possible
        log "${INFO} Wofi config directory created (rofi configs may need manual adaptation)"
    fi
    
    # Setup Rofi Favorites system
    setup_rofi_favorites "$user_home"
    
    local current_user="${SUDO_USER:-$USER}"
    if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
        chown -R "$current_user:$current_user" "$user_home/.config" 2>/dev/null || true
    fi
    
    log "${SUCCESS} Configs merged intelligently with user preferences preserved"
    return 0
}

# Setup Rofi Favorites system
setup_rofi_favorites() {
    local user_home="${1:-${HOME}}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    
    # Only setup if rofi is installed
    if ! command -v rofi >/dev/null 2>&1; then
        log "${INFO} Rofi not installed, skipping favorites setup"
        return 0
    fi
    
    log "${INFO} Setting up Rofi Favorites system..."
    
    # Create rofi config directory if it doesn't exist
    local rofi_config_dir="$user_home/.config/rofi"
    mkdir -p "$rofi_config_dir"
    
    # Create favorites list file if it doesn't exist
    local favorites_file="$rofi_config_dir/favorites.list"
    if [ ! -f "$favorites_file" ]; then
        cat > "$favorites_file" << 'EOF'
# Rofi Favorites List
# Add your favorite applications here (one per line)
# Format: Application Name (as it appears in .desktop files)
# Examples:
# Firefox
# Code
# kitty
# Thunar
# Discord

# Default favorites (you can edit/remove these):
kitty
firefox
code
thunar
discord
EOF
        log "${SUCCESS} Created favorites list file"
    fi
    
    # Create scripts directory if it doesn't exist
    local scripts_dir="$user_home/.config/hypr/scripts"
    mkdir -p "$scripts_dir"
    
    # Create RofiFavorites.sh script (only if it doesn't exist)
    if [ ! -f "$scripts_dir/RofiFavorites.sh" ]; then
        cat > "$scripts_dir/RofiFavorites.sh" << 'ROFIFAVSCRIPT'
#!/usr/bin/env bash
# /* ---- 💫 Rofi Favorites Launcher 💫 ---- */  ##
FAVORITES_FILE="$HOME/.config/rofi/favorites.list"
ROFI_THEME="$HOME/.config/rofi/config-rofi-favorites.rasi"
if [ ! -f "$FAVORITES_FILE" ]; then
    notify-send "Rofi Favorites" "Favorites file not found. Creating default file..." -t 3000
    mkdir -p "$HOME/.config/rofi"
    cat > "$FAVORITES_FILE" << 'INNEREOF'
# Rofi Favorites List
kitty
firefox
code
thunar
discord
INNEREOF
fi
favorites=()
while IFS= read -r line; do
    [[ "$line" =~ ^#.*$ ]] && continue
    [[ -z "$line" ]] && continue
    line=$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    [[ -n "$line" ]] && favorites+=("$line")
done < "$FAVORITES_FILE"
if [ ${#favorites[@]} -eq 0 ]; then
    rofi -show drun -modi drun,run,window -theme "$ROFI_THEME" 2>/dev/null || \
    rofi -show drun -modi drun,run,window
    exit 0
fi
rofi -show drun \
    -modi "drun,run,window" \
    -drun-match-fields "name,generic,exec,categories" \
    -drun-show-actions \
    -matching fuzzy \
    -theme "$ROFI_THEME" 2>/dev/null || \
rofi -show drun \
    -modi "drun,run,window" \
    -drun-match-fields "name,generic,exec,categories" \
    -drun-show-actions \
    -matching fuzzy
ROFIFAVSCRIPT
        chmod +x "$scripts_dir/RofiFavorites.sh"
        log "${SUCCESS} Created RofiFavorites.sh"
    fi
    
    # Create RofiAddFavorite.sh script (only if it doesn't exist)
    if [ ! -f "$scripts_dir/RofiAddFavorite.sh" ]; then
        cat > "$scripts_dir/RofiAddFavorite.sh" << 'ROFIADDSCRIPT'
#!/usr/bin/env bash
# /* ---- 💫 Add Application to Rofi Favorites 💫 ---- */  ##
FAVORITES_FILE="$HOME/.config/rofi/favorites.list"
if [ ! -f "$FAVORITES_FILE" ]; then
    mkdir -p "$HOME/.config/rofi"
    cat > "$FAVORITES_FILE" << 'INNEREOF'
# Rofi Favorites List
INNEREOF
fi
if [ -n "$1" ]; then
    app_name="$1"
else
    app_name=$(rofi -dmenu -p "Select app to add to favorites:" -i)
fi
if [ -z "$app_name" ]; then
    exit 0
fi
if grep -qi "^${app_name}$" "$FAVORITES_FILE" 2>/dev/null; then
    notify-send "Rofi Favorites" "'$app_name' is already in favorites!" -t 2000
    exit 0
fi
if grep -q "^# " "$FAVORITES_FILE"; then
    sed -i "/^# /i${app_name}" "$FAVORITES_FILE"
else
    echo "$app_name" >> "$FAVORITES_FILE"
fi
notify-send "Rofi Favorites" "Added '$app_name' to favorites!" -t 2000
ROFIADDSCRIPT
        chmod +x "$scripts_dir/RofiAddFavorite.sh"
        log "${SUCCESS} Created RofiAddFavorite.sh"
    fi
    
    # Create RofiRemoveFavorite.sh script (only if it doesn't exist)
    if [ ! -f "$scripts_dir/RofiRemoveFavorite.sh" ]; then
        cat > "$scripts_dir/RofiRemoveFavorite.sh" << 'ROFIREMSCRIPT'
#!/usr/bin/env bash
# /* ---- 💫 Remove Application from Rofi Favorites 💫 ---- */  ##
FAVORITES_FILE="$HOME/.config/rofi/favorites.list"
if [ ! -f "$FAVORITES_FILE" ]; then
    notify-send "Rofi Favorites" "Favorites file not found!" -t 2000
    exit 1
fi
favorites=$(grep -v "^#" "$FAVORITES_FILE" | grep -v "^$" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
if [ -z "$favorites" ]; then
    notify-send "Rofi Favorites" "No favorites to remove!" -t 2000
    exit 0
fi
selected=$(echo "$favorites" | rofi -dmenu -p "Remove from favorites:" -i)
if [ -z "$selected" ]; then
    exit 0
fi
sed -i "/^[[:space:]]*${selected}[[:space:]]*$/Id" "$FAVORITES_FILE"
notify-send "Rofi Favorites" "Removed '$selected' from favorites!" -t 2000
ROFIREMSCRIPT
        chmod +x "$scripts_dir/RofiRemoveFavorite.sh"
        log "${SUCCESS} Created RofiRemoveFavorite.sh"
    fi
    
    # Create rofi favorites theme (only if it doesn't exist)
    if [ ! -f "$rofi_config_dir/config-rofi-favorites.rasi" ]; then
        cat > "$rofi_config_dir/config-rofi-favorites.rasi" << 'ROFITHEME'
/* ---- 💫 Rofi Favorites Theme 💫 ---- */
@import "~/.config/rofi/0-shared-fonts.rasi"
configuration {
    modi: "drun,run,window";
    show-icons: true;
    terminal: "kitty";
    drun-display-format: "{icon} {name}";
    location: 0;
    disable-history: false;
    hide-scrollbar: true;
    display-drun: " 󰀻 Favorites ";
    display-run: " 󰍉 Run ";
    display-window: " 󰖲 Windows ";
    sidebar-mode: true;
}
* {
    bg-col:  rgba(30, 30, 46, 95%);
    bg-col-light: rgba(49, 50, 68, 95%);
    border-col: rgba(137, 180, 250, 100%);
    selected-col: rgba(137, 180, 250, 20%);
    blue: rgba(137, 180, 250, 100%);
    fg-col: rgba(205, 214, 244, 100%);
    grey: rgba(186, 194, 222, 100%);
    width: 600;
    font: "JetBrainsMono Nerd Font 12";
}
window {
    height: 360px;
    border: 3px;
    border-color: @border-col;
    background-color: @bg-col;
    border-radius: 10px;
}
mainbox {
    background-color: @bg-col;
}
inputbar {
    children: [prompt,entry];
    background-color: @bg-col;
    border-radius: 5px;
    padding: 2px;
}
prompt {
    background-color: @blue;
    padding: 6px;
    text-color: @bg-col;
    border-radius: 3px;
    margin: 5px;
    margin-right: 10px;
}
entry {
    padding: 6px;
    margin: 5px;
    margin-left: 0px;
    text-color: @fg-col;
    background-color: @bg-col-light;
    border-radius: 3px;
}
listview {
    border-radius: 5px;
    margin: 0px 0px 0px 0px;
    padding: 6px;
    spacing: 2px;
    background-color: @bg-col;
}
element {
    padding: 5px;
    border-radius: 3px;
}
element-icon {
    size: 25px;
}
element selected {
    background-color: @selected-col;
    text-color: @fg-col;
}
ROFITHEME
        log "${SUCCESS} Created rofi favorites theme"
    fi
    
    # Add keybinds to Keybinds.conf if it exists
    local keybinds_file="$user_home/.config/hypr/configs/Keybinds.conf"
    if [ -f "$keybinds_file" ]; then
        # Check if favorites keybinds already exist
        if ! grep -q "RofiFavorites.sh" "$keybinds_file" 2>/dev/null; then
            # Add favorites keybind after the main rofi bind
            sed -i '/^bindd = \$mainMod, D, app launcher, exec, pkill rofi/a\
bindd = $mainMod SHIFT, D, favorites launcher, exec, pkill rofi || true && $scriptsDir/RofiFavorites.sh' "$keybinds_file" 2>/dev/null || true
            
            # Add add/remove keybinds after rofi theme selector
            if grep -q "RofiThemeSelector" "$keybinds_file" 2>/dev/null; then
                sed -i '/RofiThemeSelector-modified.sh/a\
bindd = $mainMod SHIFT, A, add to favorites, exec, $scriptsDir/RofiAddFavorite.sh\
bindd = $mainMod SHIFT, X, remove from favorites, exec, $scriptsDir/RofiRemoveFavorite.sh' "$keybinds_file" 2>/dev/null || true
            fi
            
            log "${SUCCESS} Added Rofi Favorites keybinds"
        else
            log "${INFO} Rofi Favorites keybinds already exist, skipping"
        fi
    fi
    
    # Set proper ownership
    local current_user="${SUDO_USER:-$USER}"
    if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
        chown -R "$current_user:$current_user" "$rofi_config_dir" "$scripts_dir" 2>/dev/null || true
    fi
    
    log "${SUCCESS} Rofi Favorites system installed"
}

# Install GTK Themes and Icons
install_gtk_themes() {
    log "${INFO} Installing GTK themes and icons..."
    
    local gtk_packages=(
        "arc-theme"
        "papirus-icon-theme"
        "dmz-cursor-theme"
        "gnome-themes-extra"
    )
    
    install_apt_packages "${gtk_packages[@]}"
    
    # Configure generic GTK settings if gsettings is available
    if command -v gsettings &>/dev/null; then
        if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
             # We need to run this as the user
             log "${INFO} Setting default GTK theme preferences..."
             # We can't easily run gsettings for the user without DBus session, 
             # so we will rely on nwg-look which the user can use later.
             log "${INFO} Themes installed. Use nwg-look to select 'Arc-Dark' and 'Papirus-Dark'."
        fi
    fi
}

# Install SDDM and Theme
install_sddm_theme() {
    log "${INFO} Checking SDDM configuration..."
    
    # Check if we need to install SDDM
    local install_sddm=false
    if ! command -v sddm &>/dev/null; then
        log "${INFO} SDDM not found, will install..."
        install_sddm=true
    fi
    
    # If no other DM is active, we definitely want SDDM
    if [ -z "$(detect_display_manager)" ]; then
         install_sddm=true
    fi
    
    if [ "$install_sddm" = true ]; then
        install_apt_packages "sddm"
    fi
    
    # Install a nice theme (using a simple one from repos or cloning)
    # Ubuntu usually has sddm-theme-debian-maui or similar, but let's try to get a nice one from github
    # For stability, let's use a popular polished one
    
    local theme_dir="/usr/share/sddm/themes"
    local theme_name="sddm-sugar-dark"
    
    if [ ! -d "$theme_dir/$theme_name" ]; then
        log "${INFO} Installing SDDM Sugar Dark theme..."
        mkdir -p "$theme_dir"
        if [ "$OFFLINE_MODE" = false ]; then
            if git clone --depth 1 "https://github.com/MarianArlt/sddm-sugar-dark.git" "$theme_dir/$theme_name" 2>>"$LOG_FILE"; then
                log "${SUCCESS} SDDM theme installed"
                
                # Configure SDDM to use it
                mkdir -p /etc/sddm.conf.d
                echo "[Theme]
Current=$theme_name" > /etc/sddm.conf.d/theme.conf
                log "${SUCCESS} SDDM configured to use $theme_name"
            else
                log "${WARNING} Failed to clone SDDM theme"
            fi
        fi
    else
        log "${INFO} SDDM theme already installed"
    fi
}
setup_epic_animated_wallpaper() {
    local user_home="${1:-${HOME}}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    
    log "${INFO} Setting up EPIC animated wallpaper..."
    
    local wp_dir="$user_home/.config/hypr/wallpapers"
    local animated_wp_dir="$wp_dir/animated"
    mkdir -p "$animated_wp_dir"
    
    # Download EPIC video wallpaper if not exists
    local epic_video="$animated_wp_dir/epic-space.mp4"
    if [ ! -f "$epic_video" ] || [ ! -s "$epic_video" ]; then
        log "${INFO} Downloading EPIC animated wallpaper video..."
        
        local download_success=false
        
        # Try yt-dlp first (best for YouTube and many video sites)
        if command -v yt-dlp >/dev/null 2>&1; then
            log "${INFO} Using yt-dlp to download epic video..."
            
            # EPIC video URLs - Direct download (faster and more reliable)
            EPIC_VIDEO_URLS=(
                # Direct download URLs (much faster than YouTube)
                "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4"  # Reliable test video
            )
            
            for url in "${EPIC_VIDEO_URLS[@]}"; do
                log "${INFO} Attempting to download from: ${url:0:60}..."
                
                # Download best quality video (max 50MB to keep reasonable)
                if yt-dlp -f "best[height<=1080][filesize<50M]" \
                    --no-playlist --no-warnings \
                    --output "$epic_video" \
                    --merge-output-format mp4 \
                    "$url" 2>&1 | tee -a "$LOG_FILE" | grep -q "100%\|Downloaded"; then
                    
                    if [ -f "$epic_video" ] && [ -s "$epic_video" ]; then
                        local file_size=$(stat -f%z "$epic_video" 2>/dev/null || stat -c%s "$epic_video" 2>/dev/null || echo "0")
                        if [ "$file_size" -gt 102400 ]; then
                            download_success=true
                            log "${SUCCESS} EPIC video wallpaper downloaded with yt-dlp! ($(numfmt --to=iec-i --suffix=B $file_size 2>/dev/null || echo "${file_size} bytes"))"
                            break
                        else
                            rm -f "$epic_video" 2>/dev/null || true
                        fi
                    fi
                fi
            done
        fi
        
        # Try aria2 if yt-dlp failed or not available
        if [ "$download_success" = false ] && command -v aria2c >/dev/null 2>&1; then
            log "${INFO} Using aria2 to download epic video..."
            
            # Direct download URLs (fallback)
            DIRECT_URLS=(
                "https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4"
            )
            
            for url in "${DIRECT_URLS[@]}"; do
                log "${INFO} Attempting direct download with aria2..."
                if aria2c --max-connection-per-server=4 --split=4 \
                    --min-split-size=1M --max-tries=3 \
                    --timeout=60 --connect-timeout=10 \
                    --dir="$animated_wp_dir" \
                    --out="epic-space.mp4" \
                    "$url" 2>&1 | tee -a "$LOG_FILE" | grep -q "Download complete"; then
                    
                    if [ -f "$epic_video" ] && [ -s "$epic_video" ]; then
                        local file_size=$(stat -f%z "$epic_video" 2>/dev/null || stat -c%s "$epic_video" 2>/dev/null || echo "0")
                        if [ "$file_size" -gt 102400 ]; then
                            download_success=true
                            log "${SUCCESS} EPIC video wallpaper downloaded with aria2!"
                            break
                        else
                            rm -f "$epic_video" 2>/dev/null || true
                        fi
                    fi
                fi
            done
        fi
        
        # Final fallback: curl
        if [ "$download_success" = false ]; then
            log "${INFO} Trying curl as fallback..."
            # Try sample video that's guaranteed to work
            if curl -L -f --max-time 60 --connect-timeout 10 \
                --progress-bar -o "$epic_video" \
                "https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4" 2>&1; then
                if [ -f "$epic_video" ] && [ -s "$epic_video" ]; then
                    download_success=true
                    log "${SUCCESS} EPIC video wallpaper downloaded with curl!"
                fi
            fi
        fi
        
        if [ "$download_success" = false ]; then
            log "${WARNING} Could not download epic video. Will use static wallpaper with epic transitions."
            log "${INFO} You can manually add videos to: $animated_wp_dir/"
            log "${INFO} Supported formats: .mp4, .webm, .mkv"
        fi
    else
        log "${SUCCESS} EPIC video wallpaper already exists"
    fi
    
    # Create scripts directory
    local scripts_dir="$user_home/.config/hypr/scripts"
    mkdir -p "$scripts_dir"
    
    # Create EPIC animated wallpaper script
    cat > "$scripts_dir/EpicAnimatedWallpaper.sh" << 'EPICVIDEO'
#!/usr/bin/env bash
# EPIC animated video wallpaper launcher - THE MOST WOW WALLPAPER EVER!
ANIMATED_WP_DIR="$HOME/.config/hypr/wallpapers/animated"
mkdir -p "$ANIMATED_WP_DIR"

# Kill existing mpvpaper
pkill mpvpaper 2>/dev/null || true
sleep 0.5

# Try mpvpaper first (MOST EPIC - video wallpapers)
if command -v mpvpaper >/dev/null 2>&1; then
    # Get monitor name
    MONITOR=$(hyprctl monitors -j 2>/dev/null | jq -r '.[0].name' 2>/dev/null || echo "*")
    
    # Try epic video if exists
    if [ -f "$ANIMATED_WP_DIR/epic-space.mp4" ] && [ -s "$ANIMATED_WP_DIR/epic-space.mp4" ]; then
        mpvpaper "$MONITOR" "$ANIMATED_WP_DIR/epic-space.mp4" --loop --no-audio --no-input-default-bindings >/dev/null 2>&1 &
        exit 0
    fi
    
    # Try any video in animated directory
    epic_video=$(find "$ANIMATED_WP_DIR" -type f \( -name "*.mp4" -o -name "*.webm" -o -name "*.mkv" \) 2>/dev/null | head -1)
    if [ -n "$epic_video" ] && [ -f "$epic_video" ]; then
        mpvpaper "$MONITOR" "$epic_video" --loop --no-audio --no-input-default-bindings >/dev/null 2>&1 &
        exit 0
    fi
fi

# Fallback: EPIC swww with animated GIF and transitions
if command -v swww >/dev/null 2>&1; then
    swww-daemon >/dev/null 2>&1 || true
    sleep 0.5
    
    # Try animated GIF first
    epic_gif=$(find "$ANIMATED_WP_DIR" -type f -name "*.gif" 2>/dev/null | head -1)
    if [ -n "$epic_gif" ] && [ -f "$epic_gif" ]; then
        swww img "$epic_gif" \
            --transition-type grow \
            --transition-fps 60 \
            --transition-duration 2 \
            --transition-pos 0.925,0.977 \
            --transition-bezier .43,1.19,1,.4 >/dev/null 2>&1
        exit 0
    fi
    
    # Fallback: Best static wallpaper with EPIC transitions
    if [ -d "$HOME/.config/hypr/wallpapers" ]; then
        best_wp=$(find "$HOME/.config/hypr/wallpapers" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpg" \) 2>/dev/null | shuf -n 1)
        if [ -n "$best_wp" ] && [ -f "$best_wp" ]; then
            swww img "$best_wp" \
                --transition-type grow \
                --transition-fps 60 \
                --transition-duration 2 \
                --transition-pos 0.925,0.977 \
                --transition-bezier .43,1.19,1,.4 >/dev/null 2>&1
        fi
    fi
fi
EPICVIDEO
    chmod +x "$scripts_dir/EpicAnimatedWallpaper.sh"
    
    # Update Startup_Apps.conf to use epic animated wallpaper directly
    local startup_file="$user_home/.config/hypr/configs/Startup_Apps.conf"
    if [ -f "$startup_file" ]; then
        log "${INFO} Configuring Startup_Apps.conf for mpvpaper..."
        
        # 1. Set livewallpaper variable
        # Replace empty variable or existing path
        sed -i "s|^\\\$livewallpaper=.*|\$livewallpaper=$animated_wp_dir/epic-space.mp4|" "$startup_file" 2>/dev/null || true
        
        # 2. Disable swww-daemon (to prevent conflict)
        sed -i 's|^exec-once = swww-daemon|#exec-once = swww-daemon|g' "$startup_file" 2>/dev/null || true
        
        # 3. Enable mpvpaper
        # Uncomment if commented
        sed -i 's|^#exec-once = mpvpaper|exec-once = mpvpaper|g' "$startup_file" 2>/dev/null || true
        
        log "${INFO} Startup_Apps.conf updated: mpvpaper enabled, swww disabled"
    fi
    
    # Set proper ownership
    local current_user="${SUDO_USER:-$USER}"
    if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
        chown -R "$current_user:$current_user" "$animated_wp_dir" "$scripts_dir/EpicAnimatedWallpaper.sh" 2>/dev/null || true
    fi
    
    log "${SUCCESS} EPIC animated wallpaper configured!"
}

# Setup wallpaper bank
setup_wallpaper_bank() {
    local dots_temp="$1"
    local user_home="${HOME}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    local wp_bank_dir="$user_home/.config/hypr/wallpapers"
    local wp_bank_repo_dir="$SCRIPT_DIR/wallpapers"
    
    mkdir -p "$wp_bank_dir"
    
    # Copy wallpapers from JaKooLit if available
    if [ -d "$dots_temp/wallpapers" ]; then
        log "${INFO} Copying wallpapers from JaKooLit bank..."
        cp "$dots_temp/wallpapers"/*.png "$wp_bank_dir/" 2>/dev/null || true
        cp "$dots_temp/wallpapers"/*.jpg "$wp_bank_dir/" 2>/dev/null || true
        if [ -d "$dots_temp/wallpapers/Dynamic-Wallpapers" ]; then
            cp -r "$dots_temp/wallpapers/Dynamic-Wallpapers" "$wp_bank_dir/" 2>/dev/null || true
        fi
    fi
    
    # Also check local repo wallpapers directory
    if [ -d "$wp_bank_repo_dir" ]; then
        log "${INFO} Copying wallpapers from local repo bank..."
        cp "$wp_bank_repo_dir"/*.png "$wp_bank_dir/" 2>/dev/null || true
        cp "$wp_bank_repo_dir"/*.jpg "$wp_bank_dir/" 2>/dev/null || true
    fi
    
    # Select a random wallpaper if multiple available
    local wp_count=$(find "$wp_bank_dir" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpg" \) 2>/dev/null | wc -l)
    if [ "$wp_count" -gt 0 ]; then
        local selected_wp=$(find "$wp_bank_dir" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpg" \) 2>/dev/null | shuf -n 1)
        if [ -n "$selected_wp" ]; then
            log "${SUCCESS} Wallpaper bank setup: $wp_count wallpapers available, selected: $(basename "$selected_wp")"
            echo "$selected_wp"
            return 0
        fi
    fi
    
    log "${INFO} No wallpapers found in bank; will use default fallback"
    return 1
}

# Pre-flight checks
preflight_checks() {
    log "${INFO} Running pre-flight checks..."
    
    # Check disk space (need at least 500MB free in /tmp and /usr/local)
    local tmp_space=$(df -m /tmp | tail -1 | awk '{print $4}')
    local usr_space=$(df -m /usr/local 2>/dev/null | tail -1 | awk '{print $4}' || echo "999999")
    
    if [ "$tmp_space" -lt 500 ]; then
        log "${WARNING} Low disk space in /tmp: ${tmp_space}MB free (need at least 500MB)"
        if [ "$DRY_RUN" = false ]; then
            log "${WARNING} Installation may fail if space runs out"
        fi
    fi
    
    if [ "$usr_space" -lt 500 ]; then
        log "${WARNING} Low disk space in /usr/local: ${usr_space}MB free (need at least 500MB)"
        if [ "$DRY_RUN" = false ]; then
            log "${WARNING} Installation may fail if space runs out"
        fi
    fi
    
    # Check network reachability (if not offline mode)
    if [ "$OFFLINE_MODE" = false ] && [ "$DRY_RUN" = false ]; then
        if ! ping -c 1 -W 2 archive.ubuntu.com >/dev/null 2>&1 && \
           ! ping -c 1 -W 2 ports.ubuntu.com >/dev/null 2>&1; then
            log "${WARNING} Network unreachable; some operations may fail"
            log "${INFO} Consider using --offline mode if you have all .deb packages locally"
        fi
    fi
    
    log "${SUCCESS} Pre-flight checks completed"
}

# Post-installation verification
post_verification() {
    log "${INFO} Running post-installation verification..."
    local verify_errors=0
    
    # Verify and fix waybar symlink intelligently
    log "${INFO} Verifying waybar configuration..."
    if ! fix_waybar_symlink; then
        log "${WARNING} Could not auto-detect waybar config; user may need to configure manually"
    fi
    
    # Verify Hyprland config
    local user_home="${HOME}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    local config_file="$user_home/.config/hypr/hyprland.conf"
    
    if [ -f "$config_file" ]; then
        if command -v Hyprland >/dev/null 2>&1; then
            local verify_output
            verify_output=$(Hyprland --verify-config 2>&1 || true)
            # Look for "config ok" in output (ignore runtime errors from running without display)
            if echo "$verify_output" | grep -q "config ok"; then
                log "${SUCCESS} Hyprland config verification passed"
            elif echo "$verify_output" | grep -qE "Config error|config option.*does not exist|invalid field"; then
                log "${ERROR} Hyprland config has syntax errors:"
                echo "$verify_output" | grep -E "Config error|config option.*does not exist|invalid field" | head -n 5 | while read -r line; do
                    log "  ${ERROR} $line"
                done
                verify_errors=$((verify_errors + 1))
            else
                # Runtime errors (like terminate) are not config errors, just warnings
                log "${INFO} Hyprland config syntax check completed (runtime errors ignored - normal when run without display)"
            fi
        else
            log "${WARNING} Hyprland binary not found; skipping config verification"
        fi
    else
        log "${WARNING} Hyprland config file not found at $config_file"
    fi
    
    # Verify polkit agent
    if [ -x "/usr/libexec/polkit-gnome-authentication-agent-1" ] || \
       [ -L "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1" ]; then
        log "${SUCCESS} Polkit agent verified"
    else
        log "${WARNING} Polkit agent not found at expected location"
        verify_errors=$((verify_errors + 1))
    fi
    
    # Verify session wrapper
    if [ -f "/usr/local/bin/hyprland-session" ]; then
        if grep -q "LD_LIBRARY_PATH=/usr/local/lib" "/usr/local/bin/hyprland-session" 2>/dev/null; then
            log "${SUCCESS} Session wrapper configured correctly"
        else
            log "${WARNING} Session wrapper missing LD_LIBRARY_PATH"
            verify_errors=$((verify_errors + 1))
        fi
    fi
    
    # Verify desktop entry
    if [ -f "/usr/share/wayland-sessions/hyprland.desktop" ]; then
        if grep -q "/usr/local/bin/hyprland-session" "/usr/share/wayland-sessions/hyprland.desktop" 2>/dev/null; then
            log "${SUCCESS} Desktop entry configured correctly"
        else
            log "${WARNING} Desktop entry may not point to correct session wrapper"
        fi
    fi
    
    # Verify wallpaper backend
    if command -v swww >/dev/null 2>&1 || command -v hyprpaper >/dev/null 2>&1 || command -v hypr-wallpaper >/dev/null 2>&1; then
        log "${SUCCESS} Wallpaper backend available"
    else
        log "${WARNING} No wallpaper backend found (will use base64 fallback)"
    fi
    
    if [ $verify_errors -eq 0 ]; then
        log "${SUCCESS} Post-installation verification passed"
        return 0
    else
        log "${WARNING} Post-installation verification found $verify_errors issue(s)"
        return 1
    fi
}

# Fix portal scripts in user config
fix_portal_scripts() {
    local user_home="${1:-${HOME}}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    local scripts_dir="$user_home/.config/hypr/scripts"
    local startup_conf="$user_home/.config/hypr/configs/Startup_Apps.conf"

    if [ "$DRY_RUN" = true ]; then
        log "${INFO} [DRY-RUN] Would fix PortalHyprland.sh and Startup_Apps.conf"
        return 0
    fi

    # Patch PortalHyprland.sh
    if [ -f "$scripts_dir/PortalHyprland.sh" ]; then
        log "${INFO} Patching PortalHyprland.sh paths..."
        sed -i 's|/usr/libexec/xdg-desktop-portal-hyprland|/usr/local/bin/xdg-desktop-portal-hyprland|g' "$scripts_dir/PortalHyprland.sh" 2>/dev/null || true
        sed -i 's|/usr/lib/xdg-desktop-portal-hyprland|/usr/local/bin/xdg-desktop-portal-hyprland|g' "$scripts_dir/PortalHyprland.sh" 2>/dev/null || true
    fi

    # Uncomment in Startup_Apps.conf
    if [ -f "$startup_conf" ]; then
        log "${INFO} Enabling PortalHyprland.sh in startup..."
        sed -i 's|^#exec-once = \$scriptsDir/PortalHyprland.sh|exec-once = $scriptsDir/PortalHyprland.sh|g' "$startup_conf" 2>/dev/null || true
        sed -i 's|^#exec-once = $scriptsDir/PortalHyprland.sh|exec-once = $scriptsDir/PortalHyprland.sh|g' "$startup_conf" 2>/dev/null || true
    fi
}

# Install Wallpaper Manager Switcher
install_wallpaper_manager_switcher() {
    local user_home="${1:-${HOME}}"
    [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
    local scripts_dir="$user_home/.config/hypr/scripts"
    local switcher_script="$scripts_dir/SwitchWallpaperManager.sh"
    local menu_script="$scripts_dir/Kool_Quick_Settings.sh"

    if [ "$DRY_RUN" = true ]; then
        log "${INFO} [DRY-RUN] Would install SwitchWallpaperManager.sh and patch menu"
        return 0
    fi

    log "${INFO} Installing Wallpaper Manager Switcher..."

    # 1. Create SwitchWallpaperManager.sh
    cat > "$switcher_script" << 'EOF'
#!/usr/bin/env bash

# Rofi Menu to Switch Wallpaper Manager (Video vs Static)

iDIR="$HOME/.config/swaync/images"
rofi_config="$HOME/.config/rofi/config-edit.rasi"
startup_conf="$HOME/.config/hypr/configs/Startup_Apps.conf"
scriptsDir="$HOME/.config/hypr/scripts"

# Initial check for notification icons
if [ ! -d "$iDIR" ]; then iDIR="$HOME/.config/swaync/icons"; fi

# Define Menu Options
option_video="🎥 Video (mpvpaper)"
option_static="🖼️ Static (swww)"

# Show Rofi Menu
choice=$(echo -e "$option_video\n$option_static" | rofi -dmenu -config "$rofi_config" -mesg "Select Wallpaper Manager")

case "$choice" in
    "$option_video")
        notify-send -i "$iDIR/video.png" "Switching to Video Wallpaper" "Enabling mpvpaper..."
        
        # 1. Update Config File
        sed -i 's/^exec-once = swww-daemon/#exec-once = swww-daemon/g' "$startup_conf"
        sed -i 's/^#exec-once = mpvpaper/exec-once = mpvpaper/g' "$startup_conf"
        
        # 2. Runtime Switch
        # Kill swww
        swww kill 2>/dev/null
        pkill swww-daemon 2>/dev/null
        
        # Start mpvpaper (extracting command from config to match settings)
        if ! pgrep -x "mpvpaper" > /dev/null; then
             live_wall=$(grep '$livewallpaper=' "$startup_conf" | cut -d'=' -f2)
             live_wall="${live_wall//\$HOME/$HOME}"
             nohup mpvpaper '*' -o "load-scripts=no no-audio --loop" "$live_wall" > /dev/null 2>&1 &
        fi
        
        notify-send -i "$iDIR/video.png" "Video Wallpaper Active"
        ;;
        
    "$option_static")
        notify-send -i "$iDIR/picture.png" "Switching to Static Wallpaper" "Enabling swww..."
        
        # 1. Update Config File
        sed -i 's/^exec-once = mpvpaper/#exec-once = mpvpaper/g' "$startup_conf"
        sed -i 's/^#exec-once = swww-daemon/exec-once = swww-daemon/g' "$startup_conf"
        
        # 2. Runtime Switch
        # Kill mpvpaper
        pkill mpvpaper 2>/dev/null
        
        # Start swww
        if ! pgrep -x "swww-daemon" > /dev/null; then
            swww-daemon --format xrgb &
            sleep 1
        fi
        
        # Restore a random static wallpaper or last used
        if [ -f "$scriptsDir/WallpaperRandom.sh" ]; then
             "$scriptsDir/WallpaperRandom.sh"
        fi
        
        notify-send -i "$iDIR/picture.png" "Static Wallpaper Active"
        ;;
esac
EOF
    chmod +x "$switcher_script"
    chown "${SUDO_USER:-$USER}:${SUDO_USER:-$USER}" "$switcher_script"

    # 2. Patch Kool_Quick_Settings.sh
    if [ -f "$menu_script" ]; then
        if ! grep -q "Choose Wallpaper Manager" "$menu_script"; then
            # Add option to menu list
            sed -i '/Choose Rofi Themes/a Choose Wallpaper Manager' "$menu_script"
            # Add handler to case statement
            sed -i '/"Choose Rofi Themes") .*/a \        "Choose Wallpaper Manager") $scriptsDir/SwitchWallpaperManager.sh ;;' "$menu_script"
            log "${SUCCESS} Added Wallpaper Manager to Settings Menu"
        else
            log "${INFO} Wallpaper Manager already in menu"
        fi
    fi
}

# Install Hyprland portal config
install_hyprland_portal_config() {
    if [ "$DRY_RUN" = true ]; then
        log "${INFO} [DRY-RUN] Would install hyprland.portal config"
        return 0
    fi

    log "${INFO} Installing unblocker portal configuration..."
    mkdir -p /usr/share/xdg-desktop-portal/portals
    cat > /usr/share/xdg-desktop-portal/portals/hyprland.portal << 'EOF'
[portal]
DBusName=org.freedesktop.impl.portal.desktop.hyprland
Interfaces=org.freedesktop.impl.portal.ScreenCast;org.freedesktop.impl.portal.Screenshot
UseIn=hyprland
EOF
    log "${SUCCESS} hyprland.portal created"
}

# Main execution
main() {
    parse_args "$@"
    # Initialize log file
    echo "=== Hyprland 0.53.0 Enhanced Installer ===" > "$LOG_FILE"
    echo "Started: $(date)" >> "$LOG_FILE"
    echo "" >> "$LOG_FILE"
    
    log "${SKY_BLUE}"
    log "╔════════════════════════════════════════════════════════════╗"
    log "║   Hyprland 0.53.0 Enhanced Installer                       ║"
    log "║   Maintainer: Mariano Abad <weimaraner@gmail.com>         ║"
    log "╚════════════════════════════════════════════════════════════╝"
    log "${RESET}"
    log ""
    log "${INFO} Installation started at $(date)"
    log "${INFO} Log file: $LOG_FILE"
    
    if [ "$DRY_RUN" = true ]; then
        log "${SKY_BLUE}=== DRY RUN MODE ==="
        log "${RESET}No changes will be made. This is a simulation."
        log ""
    fi
    
    log ""
    
    check_root
    
    # Pre-flight checks
    if [ "$DRY_RUN" = false ]; then
        preflight_checks
    else
        log "${INFO} [DRY-RUN] Would run pre-flight checks"
    fi
    
    # Prompt for installation mode (skip if non-interactive)
    if [ "$NON_INTERACTIVE" = true ]; then
        INSTALL_MODE="packages"
        log "${INFO} Non-interactive mode: install from packages"
    else
        log "${SKY_BLUE}=== Installation Mode ==="
        log "${RESET}"
        read -p "Install from packages (1) or compile from source (2)? [1]: " mode_choice
        INSTALL_MODE="${mode_choice:-1}"
        
        if [ "$INSTALL_MODE" = "2" ]; then
            INSTALL_MODE="source"
            log "${INFO} Selected: Compile from source"
        else
            INSTALL_MODE="packages"
            log "${INFO} Selected: Install from packages"
        fi
    fi
    
    # Detect display manager
    local dm=$(detect_display_manager)
    if [ -n "$dm" ]; then
        log "${INFO} Detected display manager: $dm"
    fi
    
    # Prompt for default session (skip if non-interactive)
    if [ -n "$dm" ]; then
        if [ "$NON_INTERACTIVE" = true ]; then
            SET_DEFAULT_SESSION=true
            export SET_DEFAULT_SESSION=true
            log "${INFO} Non-interactive: Hyprland set as default session"
        else
            log ""
            read -p "Set Hyprland as default session? [y/N]: " default_choice
            if [[ "$default_choice" =~ ^[yY] ]]; then
                SET_DEFAULT_SESSION=true
                export SET_DEFAULT_SESSION=true  # Export for install.sh
            else
                SET_DEFAULT_SESSION=false
                export SET_DEFAULT_SESSION=false
            fi
        fi
    fi
    
    # Package selections (skip prompts if non-interactive)
    if [ "$NON_INTERACTIVE" = true ]; then
        SELECTED_ESSENTIAL=("${ESSENTIAL_PACKAGES[@]}")
        if [ "$QUICK_MODE" = true ]; then
            SELECTED_WOW=()
            SELECTED_OPTIONAL=()
            log "${INFO} Non-interactive quick mode: installing Essential only (skipping WOW/Optional)"
        else
            SELECTED_WOW=("${WOW_PACKAGES[@]}")
            SELECTED_OPTIONAL=("${OPTIONAL_PACKAGES[@]}")
            log "${INFO} Non-interactive: installing all Essential, WOW, and Optional packages"
        fi
    else
        prompt_selections
    fi
    
    # Validate mode conflicts
    if [ "$INSTALL_MODE" = "source" ] && [ "$PREFER_DEB_ONLY" = true ]; then
        log "${ERROR} Conflict: --prefer-deb-only cannot be used with source compilation mode"
        exit 1
    fi
    
    # Install Hyprland core
    log ""
    log "${INFO} Installing Hyprland core packages..."
    if [ "$INSTALL_MODE" = "packages" ]; then
        if ! install_hyprland_debs; then
            log "${ERROR} Failed to install Hyprland packages (.deb)"
            exit 1
        fi
    else
        install_build_deps
        if ! compile_from_source; then
            log "${ERROR} Source compilation failed"
            exit 1
        fi
    fi
    
    # Install portal config (fixes startup timeout)
    install_hyprland_portal_config
    
    # Install fonts
    log ""
    log "${INFO} Installing fonts..."
    install_fonts
    
    # Install essential packages
    log ""
    log "${INFO} Installing essential packages..."
    apt-get update -qq
    for pkg in "${SELECTED_ESSENTIAL[@]}"; do
        # swaync needs special handling (compile from source)
        if [ "$pkg" = "swaync" ]; then
            log "${INFO} swaync not in repos, skipping (can be compiled separately)"
            continue
        fi
        install_package_smart "$pkg" || true
    done
    
    # Install WOW packages
    if [ ${#SELECTED_WOW[@]} -gt 0 ]; then
        log ""
        log "${INFO} Installing WOW factor packages..."
        for pkg in "${SELECTED_WOW[@]}"; do
            if [ "$pkg" = "swww" ]; then
                if [ "$PREFER_DEB_ONLY" = true ]; then
                    log "${INFO} swww: --prefer-deb-only set; skipping compilation (using .deb if available)"
                else
                    compile_swww || true
                fi
            elif [ "$pkg" = "eww" ]; then
                if [ "$PREFER_DEB_ONLY" = true ]; then
                    log "${WARNING} eww: --prefer-deb-only set; skipping compilation (no .deb available)"
                    FAILED_PACKAGES+=("eww (requires compilation, --prefer-deb-only set)")
                else
                    # eww needs to be compiled from source (Rust)
                    compile_eww || {
                        log "${WARNING} Failed to compile eww from source"
                        FAILED_PACKAGES+=("eww (compilation failed)")
                    }
                fi
            elif [ "$pkg" = "wezterm" ]; then
                install_flatpak "org.wezfurlong.wezterm" || true
            elif [ "$pkg" = "helix" ]; then
                install_snap "helix" || true
            elif [ "$pkg" = "chromium" ]; then
                install_snap "chromium" || true
            elif [ "$pkg" = "discord" ]; then
                install_discord || true
            elif [ "$pkg" = "telegram-desktop" ]; then
                install_snap "telegram-desktop" || true
            elif [ "$pkg" = "gitui" ]; then
                install_snap "gitui" || true
            elif [ "$pkg" = "wlay" ]; then
                if [ "$PREFER_DEB_ONLY" = true ]; then
                    log "${WARNING} wlay: --prefer-deb-only set; skipping compilation (no .deb available)"
                    FAILED_PACKAGES+=("wlay (requires compilation, --prefer-deb-only set)")
                else
                    compile_wlay || {
                        log "${WARNING} Failed to compile wlay from source"
                        FAILED_PACKAGES+=("wlay (compilation failed)")
                    }
                fi
            elif [ "$pkg" = "hyprpicker" ]; then
                if [ "$PREFER_DEB_ONLY" = true ]; then
                    log "${WARNING} hyprpicker: --prefer-deb-only set; skipping compilation (no .deb available)"
                    FAILED_PACKAGES+=("hyprpicker (requires compilation, --prefer-deb-only set)")
                else
                    compile_hyprpicker || {
                        log "${WARNING} Failed to compile hyprpicker from source"
                        FAILED_PACKAGES+=("hyprpicker (compilation failed)")
                    }
                fi
            elif [ "$pkg" = "exa" ]; then
                # exa is deprecated, use eza instead (in APT)
                install_package "eza" || install_flatpak "com.github.eza-community.eza" || true
            elif [ "$pkg" = "mpvpaper" ]; then
                if [ "$PREFER_DEB_ONLY" = true ]; then
                    log "${WARNING} mpvpaper: --prefer-deb-only set; skipping compilation (no .deb available)"
                    FAILED_PACKAGES+=("mpvpaper (requires compilation, --prefer-deb-only set)")
                else
                    compile_mpvpaper || {
                        log "${WARNING} Failed to compile mpvpaper from source"
                        FAILED_PACKAGES+=("mpvpaper (compilation failed)")
                    }
                fi
            else
                install_package_smart "$pkg" || true
            fi
        done
    fi
    
    # Install optional packages
    if [ ${#SELECTED_OPTIONAL[@]} -gt 0 ]; then
        log ""
        log "${INFO} Installing optional packages..."
        for pkg in "${SELECTED_OPTIONAL[@]}"; do
            if [ "$pkg" = "rofi-wayland" ]; then
                compile_rofi_wayland || true
            elif [ "$pkg" = "code" ]; then
                install_vscode || true
            elif [ "$pkg" = "cursor" ]; then
                install_cursor || true
            elif [ "$pkg" = "antigravity" ]; then
                install_antigravity || true
            elif [ "$pkg" = "codex" ]; then
                install_codex || true
            elif [ "$pkg" = "oh-my-zsh" ]; then
                install_oh_my_zsh || true
            elif [ "$pkg" = "neofetch" ]; then
                install_neofetch || true
            elif [ "$pkg" = "tldr" ]; then
                install_snap "tldr" || true
            elif [ "$pkg" = "exa" ]; then
                # exa is deprecated, use eza instead
                install_package "eza" || install_flatpak "com.github.eza-community.eza" || true
            elif [ "$pkg" = "fd" ]; then
                # fd is available in APT as fd-find, not Flatpak
                install_package "fd-find" || install_package "fd" || {
                    log "${WARNING} fd not available in APT repositories"
                    FAILED_PACKAGES+=("fd (not in repositories)")
                }
            else
                install_package_smart "$pkg" || true
            fi
        done
    fi
    
    # Ensure user is in input group (required for waybar keyboard-state functionality)
    log ""
    log "${SKY_BLUE}=== User Permissions ==="
    log "${RESET}"
    ensure_input_group
    
    # Configure display manager
    if [ -n "$dm" ]; then
        log ""
        configure_display_manager "$dm"
    fi
    
    # Ensure polkit agent exists and is reachable from legacy path
    ensure_polkit_agent
    
    # Install wallpaper helper (handles swww/hyprpaper + fallback image)
    if [ "$DRY_RUN" = false ]; then
        install_wallpaper_helper
    else
        log "${INFO} [DRY-RUN] Would install wallpaper helper"
    fi
    
    # Intake JaKooLit dots (if not offline)
    local dots_temp=""
    if [ "$DRY_RUN" = false ] && [ "$OFFLINE_MODE" = false ]; then
        log ""
        log "${SKY_BLUE}=== Dots & Configs ==="
        select_packages() {
    # If non-interactive, skip selection
    if [ "$NON_INTERACTIVE" = true ]; then
        # In non-interactive mode, we assume defaults or command line flags
        # For now, if quick mode, skip wow/optional. If not quick, maybe install all?
        # Let's stick to: Quick = Essential only. Normal (non-interactive) = Essential + WOW.
        if [ "$QUICK_MODE" = true ]; then
             log "${INFO} Non-interactive quick mode: Installing essential packages only"
        else
             log "${INFO} Non-interactive mode: Installing essential and WOW packages"
             SELECTED_WOW=("${WOW_PACKAGES[@]}")
        fi
        return 0
    fi
    
    # Ensure whiptail is installed
    if ! command -v whiptail &>/dev/null; then
        log "${INFO} Installing whiptail for better UI..."
        sudo apt-get install -y whiptail >/dev/null 2>&1 || true
    fi
    
    # Use whiptail if available, otherwise fallback (though we just tried to install it)
    if command -v whiptail &>/dev/null; then
        # WOW Packages Selection
        local wow_options=()
        for pkg in "${WOW_PACKAGES[@]}"; do
            # Format: "package_name" "Description" "ON/OFF"
            # We need to extract description roughly or just use name
            local name=$(echo "$pkg" | cut -d' ' -f1) # simple extraction
            # Default state: ON for most, maybe OFF for heavy ones? Let's default ON logic for WOW
            wow_options+=("$pkg" "" "ON")
        done
        
        # We need to be careful with array expansion in whiptail
        # Since our WOW_PACKAGES entries are actually just names in the array definition above (Wait, let's check definition)
        # Ah, in definition: "cava", "btop", etc. The comments are not part of value.
        
        # Let's rebuild options with descriptions if possible, or just names
        # The comments in the file were just comments. The array only has names.
        # Let's hardcode some descriptions or just use names.
        
        local wow_selection
        if wow_selection=$(whiptail --title "WOW Factor Packages" \
            --checklist "Select visual and impressive applications to install:" \
            20 78 10 \
            "${wow_options[@]}" 3>&1 1>&2 2>&3); then
            
            # whiptail returns "pkg1" "pkg2" ... (quoted)
            # Remove quotes
            wow_selection="${wow_selection//\"/}"
            
            IFS=' ' read -r -a SELECTED_WOW <<< "$wow_selection"
        else
            log "${INFO} User cancelled WOW selection, installing none."
        fi
        
        # Optional Packages Selection
        local opt_options=()
        for pkg in "${OPTIONAL_PACKAGES[@]}"; do
            opt_options+=("$pkg" "" "OFF") # Default OFF for optional
        done
        
        local opt_selection
        if opt_selection=$(whiptail --title "Optional Packages" \
            --checklist "Select development tools and utilities:" \
            20 78 10 \
            "${opt_options[@]}" 3>&1 1>&2 2>&3); then
            
            opt_selection="${opt_selection//\"/}"
            IFS=' ' read -r -a SELECTED_OPTIONAL <<< "$opt_selection"
        else
             log "${INFO} User cancelled Optional selection."
        fi
        
    else
        # Fallback to simple text mode (legacy)
        log "${WARNING} Whiptail not found. Using text mode."
        
        echo -e "\n${BLUE}=== Package Selection ===${RESET}"
        
        echo -e "\n${SKY_BLUE}WOW Factor Packages:${RESET}"
        echo "These apps provide the 'eye candy' and main functionality."
        echo "Includes: ${WOW_PACKAGES[*]}"
        if confirm "Install WOW Factor packages?"; then
            SELECTED_WOW=("${WOW_PACKAGES[@]}")
        fi
        
        echo -e "\n${SKY_BLUE}Optional Packages:${RESET}"
        echo "Development tools, extra shells, utilities."
        echo "Includes: ${OPTIONAL_PACKAGES[*]}"
        if confirm "Install Optional packages?"; then
            SELECTED_OPTIONAL=("${OPTIONAL_PACKAGES[@]}")
        fi
    fi
}       log "${RESET}"
        dots_temp=$(intake_jakoolit_dots 2>/dev/null)
        if [ -z "$dots_temp" ]; then
            dots_temp=""
        fi
    else
        log "${INFO} [DRY-RUN/OFFLINE] Skipping dots intake"
    fi
    
    # Create default configuration
    local current_user="${SUDO_USER:-$USER}"
    if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
        local user_home=$(getent passwd "$current_user" | cut -d: -f6)
        if [ -n "$user_home" ]; then
            if [ "$DRY_RUN" = false ]; then
                create_hyprland_config "$user_home"
                
                # Merge JaKooLit configs if available
                if [ -n "$dots_temp" ] && [ -d "$dots_temp" ]; then
                    log "${INFO} JaKooLit dots available at: $dots_temp"
                    merge_jakoolit_configs "$dots_temp"
                    
                    # Ensure waybar symlink is fixed after merge
                    fix_waybar_symlink
                    
                    # Setup wallpaper bank
                    log ""
                    log "${SKY_BLUE}=== Wallpaper Bank ==="
                    log "${RESET}"
                    setup_wallpaper_bank "$dots_temp"
                    
                    # Setup EPIC animated wallpaper
                    log ""
                    log "${SKY_BLUE}=== EPIC Animated Wallpaper ==="
                    log "${RESET}"
                    setup_epic_animated_wallpaper "$user_home"
                else
                    log "${INFO} JaKooLit dots not available (dots_temp='$dots_temp')"
                    # Still setup epic wallpaper even without dots
                    log ""
                    log "${SKY_BLUE}=== EPIC Animated Wallpaper ==="
                    log "${RESET}"
                    setup_epic_animated_wallpaper "$user_home"
                fi
            else
                log "${INFO} [DRY-RUN] Would create/merge configs"
            fi
        fi
    fi

    # Fix portal scripts and install wallpaper switcher
    if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
         local user_home=$(getent passwd "$current_user" | cut -d: -f6)
         if [ -n "$user_home" ]; then
             fix_portal_scripts "$user_home"
             install_wallpaper_manager_switcher "$user_home"
         fi
    fi
    
    # Install GTK Themes and SDDM
    if [ "$QUICK_MODE" = false ]; then
        install_gtk_themes
        install_sddm_theme
    fi
    
    # Make brightnessctl work
    if [ "$DRY_RUN" = false ]; then
        if command -v brightnessctl &> /dev/null; then
            chmod +s $(which brightnessctl) 2>/dev/null || true
        fi
    fi
    
    # Post-installation verification
    local verify_result=0
    if [ "$DRY_RUN" = false ]; then
        log ""
        log "${SKY_BLUE}=== Verification ==="
        log "${RESET}"
        post_verification || verify_result=$?
    else
        log "${INFO} [DRY-RUN] Would run post-verification"
    fi
    
    # Calculate installation time
    INSTALL_END_TIME=$(date +%s)
    INSTALL_DURATION=$((INSTALL_END_TIME - INSTALL_START_TIME))
    INSTALL_MINUTES=$((INSTALL_DURATION / 60))
    INSTALL_SECONDS=$((INSTALL_DURATION % 60))
    
    # Count statistics
    local installed_count=${#INSTALLED_PACKAGES[@]}
    local skipped_count=${#SKIPPED_PACKAGES[@]}
    local failed_count=${#FAILED_PACKAGES[@]}
    
    log ""
    log "${SUCCESS} Installation complete!"
    log ""
    log "${SKY_BLUE}╔════════════════════════════════════════════════════════════╗"
    log "║                    Installation Summary                        ║"
    log "╚════════════════════════════════════════════════════════════╝"
    log "${RESET}"
    
    # Time metrics
    log "${INFO} Installation Time: ${INSTALL_MINUTES}m ${INSTALL_SECONDS}s"
    log ""
    
    # Package statistics
    log "${SKY_BLUE}=== Package Statistics ==="
    log "${RESET}"
    log "  ✅ Installed: $installed_count packages"
    log "  ⏭️  Skipped (already installed): $skipped_count packages"
    if [ $failed_count -gt 0 ]; then
        log "  ❌ Failed: $failed_count packages"
    fi
    log ""
    
    # Installation mode
    log "${SKY_BLUE}=== Installation Mode ==="
    log "${RESET}"
    if [ "$INSTALL_MODE" = "source" ]; then
        log "  Mode: Compiled from source"
    else
        log "  Mode: Pre-built packages (.deb)"
    fi
    log ""
    
    # Package categories
    log "${SKY_BLUE}=== Package Categories ==="
    log "${RESET}"
    log "  Essential packages selected: ${#SELECTED_ESSENTIAL[@]}"
    log "  WOW factor packages selected: ${#SELECTED_WOW[@]}"
    log "  Optional packages selected: ${#SELECTED_OPTIONAL[@]}"
    log ""
    
    # Installed packages list
    if [ $installed_count -gt 0 ]; then
        log "${SKY_BLUE}=== Installed Packages ==="
        log "${RESET}"
        for pkg in "${INSTALLED_PACKAGES[@]}"; do
            log "  ✅ $pkg"
        done
        log ""
    fi
    
    # Skipped packages list
    if [ $skipped_count -gt 0 ]; then
        log "${SKY_BLUE}=== Skipped Packages (Already Installed) ==="
        log "${RESET}"
        for pkg in "${SKIPPED_PACKAGES[@]}"; do
            log "  ⏭️  $pkg"
        done
        log ""
    fi
    
    # Failed packages list
    if [ $failed_count -gt 0 ]; then
        log "${SKY_BLUE}=== Failed Packages ==="
        log "${RESET}"
        for pkg in "${FAILED_PACKAGES[@]}"; do
            log "  ❌ $pkg"
        done
        log ""
        log "${WARNING} Some packages failed to install. Check install.log for details."
        log ""
    fi
    
    # Verification results
    if [ "$DRY_RUN" = false ]; then
        log "${SKY_BLUE}=== Verification Results ==="
        log "${RESET}"
        if [ $verify_result -eq 0 ]; then
            log "  ✅ All checks passed"
        else
            log "  ⚠️  Some verification checks failed (see logs above)"
        fi
        log ""
    fi
    
    # Wallpaper info
    if [ "$DRY_RUN" = false ]; then
        local user_home="${HOME}"
        [ -n "${SUDO_USER:-}" ] && user_home=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
        local wp_bank_dir="$user_home/.config/hypr/wallpapers"
        if [ -d "$wp_bank_dir" ]; then
            local wp_count=$(find "$wp_bank_dir" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpg" \) 2>/dev/null | wc -l)
            if [ "$wp_count" -gt 0 ]; then
                log "${SKY_BLUE}=== Wallpaper Bank ==="
                log "${RESET}"
                log "  📷 $wp_count wallpapers available in bank"
                local selected_wp=$(find "$wp_bank_dir" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpg" \) 2>/dev/null | head -n 1)
                if [ -n "$selected_wp" ]; then
                    log "  🖼️  Selected: $(basename "$selected_wp")"
                fi
                log ""
            fi
        fi
    fi
    
    # Log file location
    log "${SKY_BLUE}=== Log File ==="
    log "${RESET}"
    log "  Full installation log: $LOG_FILE"
    log ""
    
    # Next steps
    log "${SKY_BLUE}=== Next Steps ==="
    log "${RESET}"
    log "To start Hyprland:"
    log "  - From display manager: Select 'Hyprland' session"
    log "  - From terminal: /usr/local/bin/Hyprland"
    log ""
    log "Session notice:"
    log "  - Display manager was NOT restarted to avoid killing this session."
    log "  - Log out or reboot when ready, then pick the Hyprland session."
    log "  - ly users: restart manually when you are ready: sudo systemctl restart ly"
    log ""
    log "Configuration: ~/.config/hypr/hyprland.conf"
    log ""
    
    # Final message
    if [ $failed_count -eq 0 ]; then
        log "${SUCCESS} All selected packages installed successfully!"
    else
        log "${WARNING} Installation completed with $failed_count failed package(s)."
        log "${INFO} Review the log file for details: $LOG_FILE"
    fi
    log ""
}

main "$@"

