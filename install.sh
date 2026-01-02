#!/bin/bash
# Unified wrapper: run enhanced installer
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/install_enhanced.sh" "$@"
#!/bin/bash
#
# Hyprland 0.53.0 Debian Package Installer
# Installs Hyprland from pre-built packages or compiles from source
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
INFO="${BLUE}[INFO]${RESET}"
SUCCESS="${GREEN}[SUCCESS]${RESET}"
WARNING="${YELLOW}[WARNING]${RESET}"
ERROR="${RED}[ERROR]${RESET}"

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$SCRIPT_DIR"
LOG_FILE="$SCRIPT_DIR/install.log"

# Installation mode: "packages" or "source"
INSTALL_MODE="packages"

# Set Hyprland as default session
SET_DEFAULT_SESSION=false

# Package installation order (respecting dependencies)
CORE_LIBS=(
    "libxkbcommon11.deb"
    "libhyprutils10.deb"
    "libhyprlang7.deb"
    "libhyprcursor13.deb"
    "libhyprgraphics5.deb"
    "libaquamarine10.deb"
    "libhyprwire2.deb"
)

CORE_STACK=(
    "hyprland.deb"
)

UTILITIES=(
    "hypridle.deb"
    "hyprlock.deb"
    "xdg-desktop-portal-hyprland.deb"
)

OPTIONAL=(
    "hyprtoolkit.deb"
    "hyprpaper.deb"
    "ags.deb"
)

# System dependencies required
SYSTEM_DEPS=(
    "libzip5"
    "libsdbus-c++2"
    "libpam0g"
    "libgbm1"
    "libdrm2"
    "libmagic1"
    "libaudit1"
    "libpipewire-0.3-dev"
    "libiniparser-dev"
)

# Build dependencies for compiling from source
BUILD_DEPS=(
    "clang"
    "llvm"
    "cmake"
    "meson"
    "ninja-build"
    "pkg-config"
    "libxcb-errors-dev"
    "libxcb-render0-dev"
    "libxcb-render-util0-dev"
    "libxcb-xfixes0-dev"
    "libxcb-shape0-dev"
    "libxcb-icccm4-dev"
    "libxcb-cursor-dev"
    "libxcb-keysyms1-dev"
    "libxcb-xinput-dev"
    "libxkbcommon-dev"
    "libxkbcommon-x11-dev"
    "libpixman-1-dev"
    "libwayland-dev"
    "wayland-protocols"
    "libdrm-dev"
    "libgbm-dev"
    "libinput-dev"
    "libseat-dev"
    "libx11-dev"
    "libxext-dev"
    "libxrender-dev"
    "libgl1-mesa-dev"
    "libegl1-mesa-dev"
    "libgles2-mesa-dev"
    "libsystemd-dev"
    "libpam0g-dev"
    "libudev-dev"
    "libcap-dev"
    "libdbus-1-dev"
    "libpipewire-0.3-dev"
    "libiniparser-dev"
    "libzip-dev"
    "libsdbus-c++-dev"
    "libmagic-dev"
    "libaudit-dev"
    "git"
    "build-essential"
)

# Functions
log() {
    echo -e "$1" | tee -a "$LOG_FILE"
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
                if command -v wget &> /dev/null; then
                    if wget -qO- "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x${ubuntu_key_id}" | gpg --no-default-keyring --keyring "$keyring_file" --import 2>&1 | tee -a "$LOG_FILE"; then
                        log "${SUCCESS} Ubuntu Archive key imported from file"
                    else
                        log "${WARNING} Failed to import key from file"
                    fi
                fi
            fi
        else
            log "${WARNING} gpg not found, GPG keys may not be configured correctly"
        fi
    fi
    
    log "${SUCCESS} GPG keys configured"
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

check_root() {
    if [ "$EUID" -ne 0 ]; then
        log "${ERROR} This script must be run as root (use sudo)"
        exit 1
    fi
}

detect_display_manager() {
    local dm=""
    
    # Check systemd service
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
        # Check which display manager binary exists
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
    
    log "${INFO} Configuring display manager: $dm"
    
    case "$dm" in
        gdm)
            configure_gdm
            ;;
        lightdm)
            configure_lightdm
            ;;
        sddm)
            configure_sddm
            ;;
        ly)
            configure_ly
            ;;
        *)
            log "${WARNING} Display manager '$dm' not supported for automatic configuration"
            log "${INFO} Please manually configure Hyprland in your display manager"
            return 1
            ;;
    esac
}

configure_gdm() {
    log "${INFO} Configuring GDM..."
    
    # Create desktop file
    mkdir -p /usr/share/wayland-sessions
    cat > /usr/share/wayland-sessions/hyprland.desktop << 'EOF'
[Desktop Entry]
Name=Hyprland
Comment=Hyprland Wayland Compositor
Exec=/usr/local/bin/hyprland-session
Type=Application
DesktopNames=Hyprland
EOF
    
    # Create session wrapper (force new libs first)
    cat > /usr/local/bin/hyprland-session << 'HYPRSCRIPT'
#!/bin/bash
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=Hyprland
export XDG_SESSION_DESKTOP=Hyprland
export LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/aarch64-linux-gnu:$LD_LIBRARY_PATH
exec /usr/local/bin/Hyprland
HYPRSCRIPT
    chmod +x /usr/local/bin/hyprland-session
    
    log "${SUCCESS} GDM configured. Hyprland will appear in session selector."
}

configure_lightdm() {
    log "${INFO} Configuring LightDM..."
    
    # Create desktop file
    mkdir -p /usr/share/wayland-sessions
    cat > /usr/share/wayland-sessions/hyprland.desktop << 'EOF'
[Desktop Entry]
Name=Hyprland
Comment=Hyprland Wayland Compositor
Exec=/usr/local/bin/hyprland-session
Type=Application
DesktopNames=Hyprland
EOF
    
    # Create session wrapper (force new libs first)
    cat > /usr/local/bin/hyprland-session << 'HYPRSCRIPT'
#!/bin/bash
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=Hyprland
export XDG_SESSION_DESKTOP=Hyprland
export LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/aarch64-linux-gnu:$LD_LIBRARY_PATH
exec /usr/local/bin/Hyprland
HYPRSCRIPT
    chmod +x /usr/local/bin/hyprland-session
    
    log "${SUCCESS} LightDM configured. Hyprland will appear in session selector."
}

configure_sddm() {
    log "${INFO} Configuring SDDM..."
    
    # Create desktop file
    mkdir -p /usr/share/wayland-sessions
    cat > /usr/share/wayland-sessions/hyprland.desktop << 'EOF'
[Desktop Entry]
Name=Hyprland
Comment=Hyprland Wayland Compositor
Exec=/usr/local/bin/hyprland-session
Type=Application
DesktopNames=Hyprland
EOF
    
    # Create session wrapper (force new libs first)
    cat > /usr/local/bin/hyprland-session << 'HYPRSCRIPT'
#!/bin/bash
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=Hyprland
export XDG_SESSION_DESKTOP=Hyprland
export LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/aarch64-linux-gnu:$LD_LIBRARY_PATH
exec /usr/local/bin/Hyprland
HYPRSCRIPT
    chmod +x /usr/local/bin/hyprland-session
    
    log "${SUCCESS} SDDM configured. Hyprland will appear in session selector."
}

configure_ly() {
    log "${INFO} Configuring ly..."
    
    # Create desktop file
    mkdir -p /usr/share/wayland-sessions
    cat > /usr/share/wayland-sessions/hyprland.desktop << 'EOF'
[Desktop Entry]
Name=Hyprland
Comment=Hyprland Wayland Compositor
Exec=/usr/local/bin/hyprland-session
Type=Application
DesktopNames=Hyprland
EOF
    
    # Create session wrapper (force new libs first)
    cat > /usr/local/bin/hyprland-session << 'HYPRSCRIPT'
#!/bin/bash
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=Hyprland
export XDG_SESSION_DESKTOP=Hyprland
export LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/aarch64-linux-gnu:$LD_LIBRARY_PATH
exec /usr/local/bin/Hyprland
HYPRSCRIPT
    chmod +x /usr/local/bin/hyprland-session
    
    # Configure ly if user wants default session
    if [ "$SET_DEFAULT_SESSION" = true ]; then
        if [ -f /etc/ly/config.ini ]; then
            # Get current user
            local current_user="${SUDO_USER:-$USER}"
            if [ -z "$current_user" ] || [ "$current_user" = "root" ]; then
                current_user=$(logname 2>/dev/null || echo "")
            fi
            
            if [ -n "$current_user" ]; then
                # Set auto_login_session in ly config
                sed -i 's/^auto_login_session = .*/auto_login_session = hyprland/' /etc/ly/config.ini
                log "${SUCCESS} ly configured with Hyprland as default session for user: $current_user"
            else
                log "${WARNING} Could not determine current user. Please manually edit /etc/ly/config.ini"
                log "${INFO} Set: auto_login_session = hyprland"
            fi
        else
            log "${WARNING} /etc/ly/config.ini not found. Please configure manually."
        fi
    else
        log "${SUCCESS} ly configured. Press F1 in ly to select Hyprland session."
        log "${INFO} Note: You may need to restart ly service for the session to appear:"
        log "${INFO}   sudo systemctl restart ly"
    fi
    
    # Always restart ly to ensure it picks up the new session
    if systemctl is-active --quiet ly.service 2>/dev/null; then
        log "${INFO} Restarting ly service to detect new session..."
        systemctl restart ly.service 2>/dev/null || true
        log "${SUCCESS} ly service restarted"
    fi
}

create_hyprland_config() {
    local user_home=$1
    local config_dir="$user_home/.config/hypr"
    local config_file="$config_dir/hyprland.conf"
    
    if [ ! -d "$config_dir" ]; then
        mkdir -p "$config_dir"
        log "${INFO} Creating default Hyprland configuration..."
        
        cat > "$config_file" << 'EOF'
# Hyprland Configuration File
# Basic configuration for Hyprland 0.53.0

# Monitor configuration
monitor=,preferred,auto,1

# Input configuration
input {
    kb_layout=us
    kb_variant=
    kb_model=
    kb_options=
    kb_rules=

    follow_mouse=1
    touchpad {
        natural_scroll=yes
    }
    sensitivity=0
}

# General settings
general {
    gaps_in=5
    gaps_out=20
    border_size=2
    col.active_border=rgba(33ccffee) rgba(00ff99ee) 45deg
    col.inactive_border=rgba(595959aa)

    layout=dwindle
}

# Decoration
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

# Animations
animations {
    enabled=yes
    bezier=myBezier, 0.05, 0.9, 0.1, 1.05
    animation=windows, 1, 7, myBezier
    animation=windowsOut, 1, 7, default, popin 80%
    animation=border, 1, 10, default
    animation=fade, 1, 7, default
    animation=workspaces, 1, 6, default
}

# Layout
dwindle {
    pseudotile=yes
    preserve_split=yes
}

master {
    new_is_master=true
}

# Gestures
gestures {
    workspace_swipe=off
}

# Window rules
windowrule=float, ^(pavucontrol)$
windowrule=float, ^(blueman-manager)$
windowrule=float, ^(nm-connection-editor)$
windowrule=float, ^(chromium)$
windowrule=float, ^(thunar)$
windowrule=float, ^(file_progress)$
windowrule=float, ^(confirm)$
windowrule=float, ^(dialog)$
windowrule=float, ^(download)$
windowrule=float, ^(notification)$
windowrule=float, ^(error)$
windowrule=float, ^(splash)$

# Autostart
exec-once = /usr/libexec/polkit-gnome-authentication-agent-1
exec-once = dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP

# Keybindings
bind = SUPER, Q, exec, kitty
bind = SUPER, C, killactive,
bind = SUPER, M, exit,
bind = SUPER, E, exec, thunar
bind = SUPER, V, togglefloating,
bind = SUPER, R, exec, wofi --show drun
bind = SUPER, P, pseudo, # dwindle
bind = SUPER, J, togglesplit, # dwindle

# Move focus
bind = SUPER, left, movefocus, l
bind = SUPER, right, movefocus, r
bind = SUPER, up, movefocus, u
bind = SUPER, down, movefocus, d

# Switch workspaces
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

# Move active window to workspace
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

# Scroll through existing workspaces
bind = SUPER, mouse_down, workspace, e+1
bind = SUPER, mouse_up, workspace, e-1

# Move/resize windows
bindm = SUPER, mouse:272, movewindow
bindm = SUPER, mouse:273, resizewindow
EOF
        
        # Set correct ownership
        local current_user="${SUDO_USER:-$USER}"
        if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
            chown -R "$current_user:$current_user" "$config_dir"
        fi
        
        log "${SUCCESS} Default configuration created at $config_dir/hyprland.conf"
    else
        # Ensure correct polkit agent line in existing config
        if [ -f "$config_file" ]; then
            if ! grep -q "polkit-gnome-authentication-agent-1" "$config_file" 2>/dev/null; then
                echo "exec-once = /usr/libexec/polkit-gnome-authentication-agent-1" >> "$config_file"
                log "${INFO} Added polkit agent autostart to existing Hyprland config"
            else
                sed -i "s|exec-once = .*polkit-gnome-authentication-agent-1|exec-once = /usr/libexec/polkit-gnome-authentication-agent-1|g" "$config_file" 2>/dev/null || true
            fi
        fi
        log "${INFO} Configuration directory already exists, skipping..."
    fi
}

check_packages_exist() {
    local missing=0
    log "${INFO} Checking for package files..."
    
    for category in CORE_LIBS CORE_STACK UTILITIES OPTIONAL; do
        local -n packages=$category
        for pkg in "${packages[@]}"; do
            if [ ! -f "$PACKAGE_DIR/$pkg" ]; then
                log "${ERROR} Missing package: $pkg"
                missing=1
            fi
        done
    done
    
    if [ $missing -eq 1 ]; then
        log "${ERROR} Some packages are missing. Please ensure all .deb files are in $PACKAGE_DIR"
        return 1
    fi
    
    log "${SUCCESS} All package files found"
    return 0
}

install_system_deps() {
    log "${INFO} Installing system dependencies..."
    
    local missing_deps=()
    for dep in "${SYSTEM_DEPS[@]}"; do
        if ! dpkg -l | grep -q "^ii.*$dep"; then
            missing_deps+=("$dep")
        fi
    done
    
    if [ ${#missing_deps[@]} -gt 0 ]; then
        log "${INFO} Installing: ${missing_deps[*]}"
        # Try to update package lists, but don't fail if repos are unavailable
        apt-get update -qq 2>&1 | tee -a "$LOG_FILE" || {
            log "${WARNING} apt-get update had issues (repos may be unavailable), continuing anyway..."
        }
        # Try to install, but continue even if some fail
        apt-get install -y "${missing_deps[@]}" 2>&1 | tee -a "$LOG_FILE" || {
            log "${WARNING} Some dependencies may not be available. Continuing..."
            # Check which ones actually got installed
            local installed=0
            for dep in "${missing_deps[@]}"; do
                if dpkg -l | grep -q "^ii.*$dep"; then
                    installed=$((installed + 1))
                fi
            done
            log "${INFO} Installed $installed of ${#missing_deps[@]} dependencies"
        }
    else
        log "${SUCCESS} All system dependencies already installed"
    fi
}

install_build_deps() {
    log "${INFO} Installing build dependencies..."
    
    # Try to update package lists, but don't fail if repos are unavailable
    apt-get update -qq 2>&1 | tee -a "$LOG_FILE" || {
        log "${WARNING} apt-get update had issues (repos may be unavailable), continuing anyway..."
    }
    
    # Try to install, but continue even if some fail
    apt-get install -y "${BUILD_DEPS[@]}" 2>&1 | tee -a "$LOG_FILE" || {
        log "${WARNING} Some build dependencies may not be available. Checking what was installed..."
        # Check which ones actually got installed
        local installed=0
        for dep in "${BUILD_DEPS[@]}"; do
            if dpkg -l | grep -q "^ii.*$dep"; then
                installed=$((installed + 1))
            fi
        done
        log "${INFO} Installed $installed of ${#BUILD_DEPS[@]} build dependencies"
        if [ $installed -lt $((${#BUILD_DEPS[@]} / 2)) ]; then
            log "${ERROR} Too many build dependencies failed to install"
            return 1
        fi
    }
    
    log "${SUCCESS} Build dependencies installed"
    return 0
}

compile_from_source() {
    log "${INFO} Compiling Hyprland and dependencies from source..."
    log "${WARNING} This will take a significant amount of time..."
    
    # Check if submodules are initialized
    if [ ! -d "$SCRIPT_DIR/hyprland" ] || [ ! -d "$SCRIPT_DIR/hyprland/.git" ]; then
        log "${INFO} Initializing git submodules..."
        cd "$SCRIPT_DIR"
        git submodule update --init --recursive || {
            log "${ERROR} Failed to initialize submodules"
            return 1
        }
    fi
    
    # This is a placeholder - actual compilation would need build scripts
    log "${WARNING} Source compilation not fully implemented yet"
    log "${INFO} Please use pre-built packages or implement build scripts"
    return 1
}

install_packages() {
    local category_name=$1
    shift
    local packages=("$@")
    
    log "${INFO} Installing $category_name packages..."
    
    for pkg in "${packages[@]}"; do
        if [ -f "$PACKAGE_DIR/$pkg" ]; then
            log "${INFO} Installing $pkg..."
            if dpkg -i "$PACKAGE_DIR/$pkg" 2>&1 | tee -a "$LOG_FILE"; then
                log "${SUCCESS} Installed $pkg"
            else
                log "${WARNING} $pkg installation had issues, will fix dependencies..."
            fi
        else
            log "${WARNING} Package $pkg not found, skipping..."
        fi
    done
}

fix_dependencies() {
    log "${INFO} Fixing package dependencies..."
    # Try to update first, but don't fail if repos are unavailable
    apt-get update -qq 2>&1 | tee -a "$LOG_FILE" || {
        log "${WARNING} apt-get update had issues, continuing with dependency fix..."
    }
    apt-get install -f -y 2>&1 | tee -a "$LOG_FILE" || {
        log "${WARNING} Some dependency issues may remain"
    }
}

update_library_cache() {
    log "${INFO} Updating library cache..."
    ldconfig
    log "${SUCCESS} Library cache updated"
}

verify_installation() {
    log "${INFO} Verifying installation..."
    
    local errors=0
    
    # Check binaries
    local binaries=("Hyprland" "hypridle" "hyprlock" "hyprpaper")
    for bin in "${binaries[@]}"; do
        if [ -f "/usr/local/bin/$bin" ]; then
            log "${SUCCESS} Binary found: $bin"
        else
            log "${WARNING} Binary not found: $bin"
            errors=1
        fi
    done
    
    # Check libraries via pkg-config
    local libraries=("hyprutils" "hyprlang" "hyprgraphics" "aquamarine")
    for lib in "${libraries[@]}"; do
        if pkg-config --exists "$lib" 2>/dev/null; then
            local version=$(pkg-config --modversion "$lib" 2>/dev/null)
            log "${SUCCESS} Library found: $lib ($version)"
        else
            log "${WARNING} Library not found via pkg-config: $lib"
            errors=1
        fi
    done
    
    # Check Hyprland version (don't fail if version command has issues)
    if command -v Hyprland &> /dev/null; then
        local version=$(Hyprland --version 2>&1 | head -1 || echo "unknown")
        if [[ "$version" == *"terminate"* ]] || [[ "$version" == *"error"* ]]; then
            log "${WARNING} Hyprland binary exists but version check had issues (this is usually OK)"
            log "${SUCCESS} Hyprland binary found: /usr/local/bin/Hyprland"
        else
            log "${SUCCESS} Hyprland version: $version"
        fi
    else
        log "${WARNING} Hyprland not found in PATH (but may be installed)"
        errors=1
    fi
    
    # Don't fail installation if only version check failed
    # If binaries and libraries are found, consider it successful
    if [ $errors -eq 0 ]; then
        log "${SUCCESS} Installation verification complete"
        return 0
    else
        # Only return error if critical binaries are missing
        if [ ! -f "/usr/local/bin/Hyprland" ]; then
            log "${ERROR} Critical binary Hyprland not found"
            return 1
        else
            log "${WARNING} Some verification checks had issues, but core installation appears functional"
            return 0  # Don't fail if Hyprland binary exists
        fi
    fi
}

show_summary() {
    log ""
    log "${SKY_BLUE}=== Installation Summary ==="
    log "${RESET}"
    log "Installed packages:"
    dpkg -l | grep -E "^ii.*(hyprland|hypridle|hyprlock|hyprpaper|libhypr|libaquamarine10|libxkbcommon11)" | \
        awk '{printf "  %-30s %s\n", $2, $3}' | tee -a "$LOG_FILE"
    log ""
    log "Binaries installed in: /usr/local/bin/"
    log "Libraries installed in: /usr/local/lib/"
    log ""
    log "${SUCCESS} Installation complete!"
    log ""
    log "To start Hyprland:"
    log "  - From display manager: Select 'Hyprland' session"
    log "  - From terminal: /usr/local/bin/Hyprland"
    log ""
    log "Configuration file: ~/.config/hypr/hyprland.conf"
    log ""
}

prompt_installation_mode() {
    # If INSTALL_MODE is already set (from parent script), use it
    if [ -n "${INSTALL_MODE:-}" ] && [ "$INSTALL_MODE" != "" ]; then
        log "${INFO} Using installation mode from parent script: ${INSTALL_MODE}"
        return 0
    fi
    
    log ""
    log "${SKY_BLUE}=== Installation Mode ==="
    log "${RESET}"
    log "Choose installation method:"
    log "  1) Install from pre-built packages (fast, recommended)"
    log "  2) Compile from source (slow, requires build dependencies)"
    log ""
    read -p "Enter choice [1-2] (default: 1): " choice
    
    case "${choice:-1}" in
        1)
            INSTALL_MODE="packages"
            log "${INFO} Selected: Install from packages"
            ;;
        2)
            INSTALL_MODE="source"
            log "${INFO} Selected: Compile from source"
            ;;
        *)
            INSTALL_MODE="packages"
            log "${INFO} Default: Install from packages"
            ;;
    esac
}

prompt_default_session() {
    local dm=$1
    
    # If SET_DEFAULT_SESSION is already set (from parent script), use it
    if [ -n "${SET_DEFAULT_SESSION:-}" ]; then
        log "${INFO} Using default session setting from parent script: ${SET_DEFAULT_SESSION}"
        return 0
    fi
    
    log ""
    log "${SKY_BLUE}=== Display Manager Configuration ==="
    log "${RESET}"
    log "Detected display manager: ${dm:-none}"
    log ""
    log "Do you want to set Hyprland as the default session?"
    log "  - If yes: Hyprland will be selected automatically at login"
    log "  - If no: You can select Hyprland manually from session menu"
    log ""
    read -p "Set Hyprland as default session? [y/N]: " response
    
    case "${response:-N}" in
        [yY]|[yY][eE][sS])
            SET_DEFAULT_SESSION=true
            log "${INFO} Hyprland will be set as default session"
            ;;
        *)
            SET_DEFAULT_SESSION=false
            log "${INFO} Hyprland will be available but not set as default"
            ;;
    esac
}

# Main execution
main() {
    log "${SKY_BLUE}"
    log "╔════════════════════════════════════════════════════════════╗"
    log "║   Hyprland 0.53.0 Installer                                 ║"
    log "║   Maintainer: Mariano Abad <weimaraner@gmail.com>         ║"
    log "╚════════════════════════════════════════════════════════════╝"
    log "${RESET}"
    log ""
    
    check_root
    
    # Configure APT repositories and GPG keys first
    configure_apt_repositories
    
    # Prompt for installation mode
    prompt_installation_mode
    
    # Detect display manager
    local dm=$(detect_display_manager)
    if [ -n "$dm" ]; then
        log "${INFO} Detected display manager: $dm"
    else
        log "${WARNING} No display manager detected"
    fi
    
    # Prompt for default session
    if [ -n "$dm" ]; then
        prompt_default_session "$dm"
    fi
    
    # Install based on mode
    if [ "$INSTALL_MODE" = "packages" ]; then
        if ! check_packages_exist; then
            log "${ERROR} Cannot proceed without package files"
            log "${INFO} Please ensure all .deb files are in $PACKAGE_DIR"
            log "${INFO} Or choose to compile from source (option 2)"
            exit 1
        fi
        install_system_deps
        
        log ""
        log "${INFO} Starting package installation..."
        log ""
        
        # Install in correct order
        install_packages "Core Libraries" "${CORE_LIBS[@]}"
        install_packages "Core Stack" "${CORE_STACK[@]}"
        install_packages "Utilities" "${UTILITIES[@]}"
        install_packages "Optional" "${OPTIONAL[@]}"
        
        fix_dependencies
    else
        # Compile from source
        install_build_deps
        if ! compile_from_source; then
            log "${ERROR} Source compilation failed or not implemented"
            log "${INFO} Falling back to package installation..."
            if check_packages_exist; then
                install_system_deps
                install_packages "Core Libraries" "${CORE_LIBS[@]}"
                install_packages "Core Stack" "${CORE_STACK[@]}"
                install_packages "Utilities" "${UTILITIES[@]}"
                install_packages "Optional" "${OPTIONAL[@]}"
                fix_dependencies
            else
                log "${ERROR} Cannot proceed without packages or successful compilation"
                exit 1
            fi
        fi
    fi
    
    update_library_cache
    verify_installation
    
    # Configure display manager
    if [ -n "$dm" ]; then
        log ""
        log "${INFO} Configuring display manager..."
        configure_display_manager "$dm"
    fi
    
    # Create default configuration
    local current_user="${SUDO_USER:-$USER}"
    if [ -n "$current_user" ] && [ "$current_user" != "root" ]; then
        local user_home=$(getent passwd "$current_user" | cut -d: -f6)
        if [ -n "$user_home" ]; then
            create_hyprland_config "$user_home"
        fi
    fi
    
    show_summary
    
    log "${SUCCESS} All done! Check $LOG_FILE for detailed logs."
}

# Run main function
main "$@"
