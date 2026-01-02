#!/bin/bash
#
# Hyprland Uninstaller
# Removes Hyprland, dependencies, and configuration installed by install_enhanced.sh
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RESET='\033[0m'

LOG_FILE="uninstall.log"

log() {
    echo -e "$1" | tee -a "$LOG_FILE"
}

check_root() {
    if [ "$EUID" -ne 0 ]; then
        if command -v sudo &> /dev/null; then
            exec sudo "$0" "$@"
        else
            log "${RED}Please run as root${RESET}"
            exit 1
        fi
    fi
}

confirm() {
    echo -ne "${YELLOW}$1 [y/N] ${RESET}"
    read -r response
    case "$response" in
        [yY][eE][sS]|[yY]) 
            true
            ;;
        *)
            false
            ;;
    esac
}

backup_config() {
    local user_home=$(getent passwd "${SUDO_USER:-$USER}" | cut -d: -f6)
    local ts=$(date +%Y%m%d_%H%M%S)
    local backup_dir="$user_home/.hyprland_backup_$ts"
    
    log "${BLUE}Backed up configurations will be in: $backup_dir${RESET}"
    mkdir -p "$backup_dir"
    
    local configs=(
        ".config/hypr"
        ".config/waybar"
        ".config/rofi"
        ".config/swaync"
        ".config/wlogout"
        ".config/kitty"
        ".config/alacritty"
        ".config/foot"
    )
    
    for conf in "${configs[@]}"; do
        if [ -d "$user_home/$conf" ] || [ -f "$user_home/$conf" ]; then
            log "Backing up $conf..."
            cp -r "$user_home/$conf" "$backup_dir/" 2>/dev/null || true
        fi
    done
    
    chown -R "${SUDO_USER:-$USER}" "$backup_dir"
}

remove_packages() {
    log "${BLUE}Removing packages...${RESET}"
    
    # List of apt packages installed by installer
    local apt_pkgs=(
        "waybar" "wofi" "wlogout" "cliphist" "wl-clipboard" "grim" "slurp" "swappy"
        "brightnessctl" "playerctl" "pavucontrol" "policykit-1-gnome" "xdg-user-dirs"
        "xdg-utils" "gvfs" "gvfs-backends" "kitty" "fastfetch"
        "cava" "btop" "mpv" "imagemagick" "thunar" "nwg-look" "nwg-displays"
        "pamixer" "qalculate-gtk" "loupe" "gnome-system-monitor" "mousepad" "nvtop"
        "wlsunset" "wob" "wshowkeys" "wvkbd" "nwg-bar" "alacritty" "foot" "neovim"
        "micro" "obs-studio" "vlc" "firefox" "lazygit" "delta"
    )

    # Remove only if installed
    local to_remove=()
    for pkg in "${apt_pkgs[@]}"; do
        if dpkg -l | grep -q "^ii  $pkg "; then
            to_remove+=("$pkg")
        fi
    done
    
    if [ ${#to_remove[@]} -gt 0 ]; then
        apt-get remove -y "${to_remove[@]}"
        apt-get autoremove -y
    fi
}

remove_local_binaries() {
    log "${BLUE}Removing custom binaries and libraries...${RESET}"
    
    local bins=(
        "/usr/local/bin/Hyprland"
        "/usr/local/bin/hyprctl"
        "/usr/local/bin/hyprpm"
        "/usr/local/bin/hypridle"
        "/usr/local/bin/hyprlock"
        "/usr/local/bin/hyprpaper"
        "/usr/local/bin/swaync"
        "/usr/local/bin/swaync-client"
        "/usr/local/bin/swww"
        "/usr/local/bin/swww-daemon"
        "/usr/local/bin/wlay"
        "/usr/local/bin/hyprpicker"
        "/usr/local/bin/rofi"
        "/usr/local/bin/ags"
        "/usr/local/bin/hyprland-session"
        "/usr/local/bin/SwitchWallpaperManager.sh"
    )
    
    for bin in "${bins[@]}"; do
        if [ -f "$bin" ]; then
            log "Removing $bin"
            rm -f "$bin"
        fi
    done
    
    # Helper script for wallpaper switcher if in specific location
    local scripts_dir=$(getent passwd "${SUDO_USER:-$USER}" | cut -d: -f6)/.config/hypr/scripts
    if [ -f "$scripts_dir/SwitchWallpaperManager.sh" ]; then
        log "Removing wallpaper switcher script from user config"
        rm -f "$scripts_dir/SwitchWallpaperManager.sh"
    fi
}

remove_local_libs() {
    # Be careful here, only remove what we know we installed into /usr/local/lib
    local lib_pattern="/usr/local/lib/libhypr* /usr/local/lib/libaquamarine* /usr/local/lib/libxkbcommon.so.11*"
    
    for lib in $lib_pattern; do
        if [ -e "$lib" ]; then # -e checks for file or directory (glob expansion)
           log "Removing libraries matching $lib"
           rm -rf $lib
        fi
    done
    
    # Update ldconfig
    ldconfig
}

remove_session() {
    log "${BLUE}Removing session files...${RESET}"
    rm -f /usr/share/wayland-sessions/hyprland.desktop
}

remove_user_configs() {
    local user_home=$(getent passwd "${SUDO_USER:-$USER}" | cut -d: -f6)
    log "${YELLOW}WARNING: This will remove configuration directories from $user_home${RESET}"
    if confirm "Do you want to delete configuration files in ~/.config/hypr and others?"; then
        rm -rf "$user_home/.config/hypr"
        rm -rf "$user_home/.config/waybar"
        rm -rf "$user_home/.config/swaync"
        # Be selective about others as they might be used by other DEs
        log "${GREEN}Configuration files removed.${RESET}"
    else
        log "${BLUE}Skipping configuration removal.${RESET}"
    fi
}

main() {
    check_root
    
    echo -e "${RED}!!! WARNNG !!!${RESET}"
    echo "This script will uninstall Hyprland and related components installed by the enhanced installer."
    echo "It will backup your configurations before deletion."
    
    if ! confirm "Are you sure you want to proceed?"; then
        echo "Aborted."
        exit 0
    fi
    
    backup_config
    remove_packages
    remove_local_binaries
    remove_local_libs
    remove_session
    remove_user_configs
    
    log "${GREEN}Uninstallation complete.${RESET}"
    log "A backup of your config was saved."
}

main "$@"
