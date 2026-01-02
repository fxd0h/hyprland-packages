# Hyprland 0.53.0 Enhanced Installer

Complete installation system for Hyprland 0.53.0 and dependencies, with support for pre-built packages or compilation from source. Includes an enhanced installer with essential applications, WOW factor apps, and optional development tools.

## Overview

This repository provides:

- **Pre-built `.deb` packages** for Hyprland 0.53.0 and all dependencies
- **Enhanced installer script** (`install_enhanced.sh`) with interactive package selection
- **Source compilation support** for building everything from source
- **Git submodules** for reproducible builds with exact version control

All packages are compiled from source code with the latest available versions and tested on Ubuntu 25.10 (arm64/amd64).

## Quick Start

### Enhanced Installer (Recommended)

The enhanced installer provides an interactive experience with package selection:

```bash
cd ~/hyprland-packages
sudo ./install_enhanced.sh
```

**Features:**
- Choose between package installation or source compilation
- Interactive selection of WOW factor applications
- Optional development tools (VSCode, Cursor, Codex, etc.)
- Automatic display manager detection and configuration
- Basic Hyprland configuration generation

### Basic Installer

For simple package installation:

```bash
cd ~/hyprland-packages
sudo ./install.sh
```

## Installation Modes

### Mode 1: Pre-built Packages (Fast)

Installs pre-compiled `.deb` packages. Recommended for most users.

**Advantages:**
- Fast installation (5-10 minutes)
- No compilation required
- Tested and verified packages

**Usage:**
```bash
sudo ./install_enhanced.sh
# Select option 1: "Install from pre-built .deb packages"
```

### Mode 2: Compile from Source (Advanced)

Compiles all components from source code. Takes 30-60 minutes but ensures latest code.

**Advantages:**
- Latest code from repositories
- Customizable build options
- Full control over compilation

**Usage:**
```bash
sudo ./install_enhanced.sh
# Select option 2: "Compile and install from source"
```

**Requirements:**
- All build dependencies (installed automatically)
- Rust toolchain (installed automatically if needed)
- 2-4 GB free disk space
- 30-60 minutes compilation time

## Package Categories

### Essential Packages (Always Installed)

These packages are automatically installed with Hyprland. The installer automatically detects the best installation method (APT, Snap, or Flatpak) for each package.

**Installation Methods:**
- **APT (Ubuntu repositories)**: waybar, wofi, wlogout, cliphist, grim, slurp, swappy, brightnessctl, playerctl, pavucontrol, kitty, fastfetch
- **Manual compilation**: swaync (not in repositories, can be compiled separately)

**Packages:**
- **waybar** - Status bar (APT)
- **wofi** - Application launcher (lightweight) (APT)
- **swaync** - Notification center (Manual - not in repos)
- **wlogout** - Logout menu (APT)
- **cliphist** - Clipboard manager (APT)
- **wl-clipboard** - Clipboard utilities (APT)
- **grim** - Screenshot tool (APT)
- **slurp** - Screen selection (APT)
- **swappy** - Screenshot editor (APT)
- **brightnessctl** - Brightness control (APT)
- **playerctl** - Media control (APT)
- **pavucontrol** - Audio control (APT)
- **policykit-1-gnome** - Polkit authentication agent (APT, preferred on Ubuntu)
- **xdg-user-dirs** - User directories (APT)
- **xdg-utils** - XDG utilities (APT)
- **gvfs** - Virtual filesystem (APT)
- **gvfs-backends** - GVFS backends (APT)
- **kitty** - Terminal emulator (APT)
- **fastfetch** - System info (APT)

### WOW Factor Packages (Selectable)

Impressive visual and functional applications. The installer automatically uses the best installation method for each package.

**Installation Methods:**
- **APT**: cava, btop, mpv, thunar, nwg-look, nwg-displays, wlsunset, wob, wshowkeys, wvkbd, nwg-bar, alacritty, foot, neovim, micro, obs-studio, vlc, firefox, lazygit, delta
- **Snap**: helix, chromium, telegram-desktop, gitui
- **Flatpak**: eww, wezterm
- **Manual compilation**: swww (Rust), wlay, hyprpicker (part of Hyprland)
- **Manual download**: discord (.deb from official site)

**Productivity & Utilities:**
- **wlsunset** - Blue light filter for Wayland (APT)
- **wob** - Progress bar overlay (APT)
- **wshowkeys** - Show pressed keys (APT)
- **wlay** - Display configuration tool (Manual - compile from source)
- **hyprpicker** - Color picker for Hyprland (Manual - compile from source)
- **wvkbd** - Virtual keyboard for Wayland (APT)

**Widgets & Customization:**
- **eww** - Elixir widgets (Flatpak: `com.github.elkowar.Eww`)
- **nwg-bar** - Application bar (APT)

**Terminals:**
- **alacritty** - GPU-accelerated terminal (APT)
- **foot** - Lightweight fast terminal (APT)
- **wezterm** - Modern terminal with tabs (Flatpak: `org.wezfurlong.wezterm`)

**Text Editors:**
- **helix** - Modern editor in Rust (Snap)
- **neovim** - Powerful modal editor (APT)
- **micro** - Simple modern editor (APT)

**Multimedia:**
- **obs-studio** - Screen recording (APT)
- **vlc** - Media player (APT)

**Browsers:**
- **firefox** - Web browser (APT)
- **chromium** - Web browser (Snap)

**Communication:**
- **discord** - Chat (Manual - download .deb from official site)
- **telegram-desktop** - Messaging (Snap)

**Development Tools:**
- **lazygit** - Git UI in terminal (APT)
- **delta** - Better diff viewer (APT)
- **gitui** - Fast Git UI (Snap)

**Other:**
- **swww** - Animated wallpapers (Manual - compile from source, Rust)
- **cava** - Audio visualizer (APT)
- **btop** - System monitor (APT)
- **mpv** - Video player (APT)
- **thunar** - File manager (APT)
- **nwg-look** - GTK theme switcher (APT)
- **nwg-displays** - Display configuration (APT)

### Optional Packages (Selectable)

Nice-to-have applications with specific installation methods.

**Installation Methods:**
- **APT**: ags, zsh, ranger, fzf, bat, fd-find, ripgrep, htop, ncdu, zoxide
- **Snap**: tldr
- **Flatpak**: exa (or use eza from APT as alternative)
- **Manual compilation**: rofi-wayland
- **Manual installation**: oh-my-zsh (git clone), neofetch (git clone or PPA), code (Flatpak or Microsoft repo), cursor (download .deb/AppImage), antigravity (Google IDE - download from official site), codex (VSCode/Cursor extension)

**Applications:**
- **rofi-wayland** - Advanced launcher (Manual - compile from source)
- **ags** - Desktop overview (APT)
- **zsh** - Z shell (APT)
- **oh-my-zsh** - Zsh framework (Manual - git clone from official repo)
- **neofetch** - System info (Manual - git clone or install from source)
- **ranger** - Terminal file manager (APT)
- **fzf** - Fuzzy finder (APT)
- **bat** - Better cat (APT)
- **exa** - Better ls (Flatpak, or use eza from APT)
- **fd-find** - Better find (APT)
- **ripgrep** - Better grep (APT)
- **htop** - Process monitor (APT)
- **ncdu** - Disk usage analyzer (APT)
- **tldr** - Simplified man pages (Snap)
- **zoxide** - Smart cd (APT)
- **code** - Visual Studio Code (Flatpak or Microsoft repository)
- **cursor** - Cursor AI code editor (Download .deb or AppImage from official site)
- **antigravity** - Google AI-powered IDE (Download from https://antigravity.google/)
- **codex** - OpenAI Codex CLI (Installed via npm or pip)

## Core Hyprland Stack

### Core Libraries

| Package | Version | Description |
|---------|---------|-------------|
| libxkbcommon11 | 1.11.0 | XKB keyboard handling library |
| libhyprutils10 | 0.11.0 | Core utilities library |
| libhyprlang7 | 0.6.7 | Configuration language parser |
| libhyprcursor13 | 0.1.13 | Cursor theme library |
| libhyprgraphics5 | 0.5.0 | Graphics rendering library |
| libaquamarine10 | 0.10.0 | Display backend implementation |
| libhyprwire2 | 0.2.1 | IPC protocol library |
| hyprland | 0.53.0 | Wayland compositor |

### Utilities

| Package | Version | Description |
|---------|---------|-------------|
| hypridle | 0.1.7 | Idle management daemon |
| hyprlock | 0.9.2 | Screen locker |
| xdg-desktop-portal-hyprland | 1.3.11 | XDG Desktop Portal backend |

### Optional Components

| Package | Version | Description |
|---------|---------|-------------|
| hyprpaper | 0.8.0 | Wallpaper utility |
| ags | 1.9.0 | Desktop overview (Aylur's GTK Shell) |
| hyprtoolkit | 0.4.1 | Development toolkit library |

## Repository Setup

### Cloning with Submodules

When cloning this repository, include submodules:

```bash
git clone --recursive <repository-url> hyprland-packages
cd hyprland-packages
```

If you already cloned without submodules:

```bash
git submodule update --init --recursive
```

### Updating Submodules

To update all submodules to their latest commits:

```bash
git submodule update --remote
```

To update a specific submodule:

```bash
git submodule update --remote hyprland
```

## Installation Process

### Step 1: Run the Installer

```bash
sudo ./install_enhanced.sh
```

### Step 2: Choose Installation Mode

- **Option 1**: Install from pre-built `.deb` packages (Recommended)
- **Option 2**: Compile and install from source (Advanced)

### Step 3: Select Packages

The installer will prompt you to select:

1. **WOW Factor packages** - Choose which impressive apps to install
2. **Optional packages** - Select development tools and utilities

**Note:** The installer automatically detects the best installation method for each package:
- Checks Ubuntu repositories (APT) first
- Falls back to Snap if available
- Uses Flatpak for sandboxed applications
- Compiles from source for packages not in repositories
- Downloads directly from official sites when needed

### Step 4: Configure Display Manager

The installer will:
- Detect your display manager (GDM, LightDM, SDDM, ly, XDM, LXDM)
- Ask if you want to set Hyprland as the default session
- Configure the display manager automatically

### Step 5: Basic Configuration

The installer creates a basic Hyprland configuration at:
```
~/.config/hypr/hyprland.conf
```

## Installation Methods

The installer uses multiple methods to ensure all packages are installed correctly:

### APT (Ubuntu Repositories)

Most packages are available in Ubuntu's official repositories and are installed via `apt-get install`.

### Snap

Some applications are installed via Snap for better isolation and automatic updates:
- helix, chromium, telegram-desktop, gitui, tldr

The installer automatically installs `snapd` if not present.

### Flatpak

Sandboxed applications are installed via Flatpak:
- eww (`com.github.elkowar.Eww`)
- wezterm (`org.wezfurlong.wezterm`)
- code (`com.visualstudio.code`)
- exa (`com.github.eza-community.eza`)

The installer automatically installs `flatpak` and adds the Flathub repository if not present.

### Manual Compilation

Some packages need to be compiled from source:
- **swaync** - Notification center
- **swww** - Animated wallpapers (Rust)
- **wlay** - Display configuration
- **hyprpicker** - Color picker (part of Hyprland)
- **rofi-wayland** - Advanced launcher

The installer includes compilation functions for these packages.

### Direct Download

Some applications are downloaded directly from official sites:
- **discord** - Downloads `.deb` from Discord's official site
- **cursor** - Downloads `.deb` or AppImage from Cursor's official site
- **antigravity** - Downloads installer from Google's official site

### CLI Tools

Some tools are installed as command-line utilities:
- **codex** - OpenAI Codex CLI installed via npm (`npm install -g @openai/codex-cli`) or pip (`pip install openai-codex-cli`)
- **oh-my-zsh** - Installed via official installer script from GitHub

## Display Manager Configuration

The installer supports automatic configuration for:

- **GDM** (GNOME Display Manager)
- **LightDM**
- **SDDM** (KDE Display Manager)
- **ly** (TUI Display Manager)
- **XDM** (X Display Manager)
- **LXDM** (Lightweight X Display Manager)

If you choose to set Hyprland as default, the installer will:
1. Create a `.desktop` session file
2. Create a session wrapper script
3. Configure the display manager (if supported)

## Source Compilation Details

When compiling from source, the installer builds components in this order:

1. **hyprutils** (v0.11.0) - Core utilities
2. **hyprlang** (v0.6.7) - Configuration parser
3. **hyprcursor** (v0.1.13) - Cursor themes
4. **hyprgraphics** (v0.5.0) - Graphics library
5. **aquamarine** (v0.10.0) - Display backend
6. **hyprwire** (v0.2.1) - IPC protocol
7. **xkbcommon** (1.11.0) - Keyboard handling (uses Meson)
8. **Hyprland** (v0.53.0) - Main compositor (with C++26 support)
9. **hypridle** (v0.1.7) - Idle daemon
10. **hyprlock** (v0.9.2) - Screen locker
11. **xdg-desktop-portal-hyprland** (v1.3.11) - Portal backend
12. **hyprtoolkit** (v0.4.1) - Development toolkit
13. **hyprpaper** (v0.8.0) - Wallpaper utility
14. **AGS** (v1.9.0) - Desktop overview (uses Meson + npm)

**Build System:**
- Most components use **CMake**
- xkbcommon and AGS use **Meson**
- AGS requires **npm** for dependencies

**Compiler:**
- Uses **Clang** by default (falls back to GCC)
- C++26 standard for Hyprland
- Optimized Release builds

## Dependencies

### System Dependencies

The installer automatically installs these if missing:

**Build Tools:**
- build-essential, cmake, ninja-build, meson
- clang, llvm
- git, curl, wget
- rustc, cargo (for Rust-based tools)
- golang, nodejs, npm (for specific tools)

**Development Libraries:**
- libwayland-dev, libxkbcommon-dev
- libpixman-1-dev, libinput-dev
- libdisplay-info-dev, libliftoff-dev
- libtomlplusplus-dev
- libegl-dev, libdrm-dev, libgbm-dev
- libudev-dev, libseat-dev
- libxcb-* (various XCB libraries)
- wayland-protocols

**Runtime Libraries:**
- libzip5, libsdbus-c++2
- libpam0g, libgbm1, libdrm2
- libmagic1, libaudit1
- libpipewire-0.3-dev
- libiniparser-dev

### Package Dependencies

Packages declare dependencies in their control files. Installation order is handled automatically.

## Installation Paths

All packages install to `/usr/local/` to avoid conflicts with system packages:

- **Libraries**: `/usr/local/lib/`
- **Headers**: `/usr/local/include/`
- **Binaries**: `/usr/local/bin/`
- **pkg-config**: `/usr/local/lib/pkgconfig/`

## Verification

After installation, verify:

```bash
Hyprland --version
```

Expected output:
```
Hyprland 0.53.0 built from branch at commit ea444c35bb23b6e34505ab6753e069de7801cc25
```

Check installed packages:
```bash
dpkg -l | grep -E "hyprland|hyprutils|hyprlang|hyprcursor|hyprgraphics|aquamarine|hyprwire"
```

## Manual Installation

If you prefer manual installation:

```bash
cd ~/hyprland-packages
sudo dpkg -i *.deb
sudo apt-get install -f
sudo ldconfig
```

## Building from Source

To rebuild packages from source:

1. Ensure all submodules are initialized:
   ```bash
   git submodule update --init --recursive
   ```

2. Use the build scripts:
   ```bash
   ./create_packages.sh  # Creates package directories
   ./copy_files.sh        # Copies compiled files
   ```

3. Install the packages:
   ```bash
   sudo ./install_enhanced.sh
   ```

## Uninstallation

To remove all packages:

```bash
sudo ./uninstall.sh
```

**Note:** The uninstallation script acts as a safety net. It will:
- **Backup** your current `~/.config/hypr` and other related configs to `~/.hyprland_backup_TIMESTAMP`
- Remove all packages installed by the enhanced installer
- Remove custom binaries (`Hyprland`, `hyprctl`, etc.) from `/usr/local/bin`
- Remove libraries and session files
- Restore your system state as much as possible
```

To remove user-installed applications, use your package manager or remove manually.

## Troubleshooting

### Dependency Resolution

If installation fails due to missing dependencies:

```bash
sudo apt-get install -f
```

### Library Path Issues

After installation, update library cache:

```bash
sudo ldconfig
```

### Conflicts with System Packages

These packages install to `/usr/local/` and should not conflict with system packages. If conflicts occur, remove system packages first:

```bash
sudo apt remove hyprland  # Remove system package if installed
sudo ./install_enhanced.sh         # Install custom packages
```

### Installer Script Issues

If the installer script fails:

1. Check the log file: `cat install.log`
2. Install packages manually: `sudo dpkg -i *.deb`
3. Fix dependencies: `sudo apt-get install -f`

### Source Compilation Issues

If source compilation fails:

1. Check build dependencies are installed
2. Verify sufficient disk space (2-4 GB)
3. Check compiler version (Clang 20+ recommended)
4. Review compilation logs in `install.log`

### Display Manager Not Detected

If your display manager is not detected:

1. Manually create session file:
   ```bash
   sudo mkdir -p /usr/share/wayland-sessions
   sudo nano /usr/share/wayland-sessions/hyprland.desktop
   ```

2. Add content:
   ```ini
   [Desktop Entry]
   Name=Hyprland
   Comment=Hyprland Wayland Compositor
   Exec=/usr/local/bin/hyprland-session
   Type=Application
   DesktopNames=Hyprland
   ```

3. Create session wrapper:
   ```bash
   sudo nano /usr/local/bin/hyprland-session
   ```

4. Add content:
   ```bash
   #!/bin/bash
   export XDG_SESSION_TYPE=wayland
   export XDG_CURRENT_DESKTOP=Hyprland
   export XDG_SESSION_DESKTOP=Hyprland
   exec /usr/local/bin/Hyprland
   ```

5. Make executable:
   ```bash
   sudo chmod +x /usr/local/bin/hyprland-session
   ```

### Polkit authentication agent missing

- The enhanced installer now installs **policykit-1-gnome** and sets the autostart entry to `/usr/libexec/polkit-gnome-authentication-agent-1`.
- For legacy paths, the installer creates a symlink at `/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1` when the binary exists in `/usr/libexec/`.
- If you still see “no polkit authentication agent found”, verify the binary exists:
  ```bash
  ls /usr/libexec/polkit-gnome-authentication-agent-1
  ```
  and ensure your Hyprland config has:
  ```
  exec-once = /usr/libexec/polkit-gnome-authentication-agent-1
  ```

## Repository Structure
- `packages/` - Contains all `.deb` packages (standardized names: `name_ver_arch.deb`)
- `install_enhanced.sh` - Main installer script
- `README.md` - Documentation
- Libraries are linked as git submodules in the root directory.

## Package Structure
Each package follows Debian package standards:
- `DEBIAN/control` - Package metadata and dependencies
- `DEBIAN/postinst` - Post-installation script (runs `ldconfig`)
- `DEBIAN/postrm` - Post-removal script (runs `ldconfig`)

## Build Information

- **Compiler**: Clang 20.1.8 (or system default)
- **Build system**: CMake 3.31 / Meson 1.7.0
- **Architecture**: arm64 / amd64
- **Target**: Ubuntu 25.10
- **Source management**: Git submodules
- **C++ Standard**: C++26 (for Hyprland)

## License

Packages are built from upstream source code. Refer to individual project licenses:

- **Hyprland**: BSD-3-Clause
- **xkbcommon**: MIT
- **Other dependencies**: See respective upstream repositories

## Maintainer

Mariano Abad <weimaraner@gmail.com>

## Notes

- These packages are not official Ubuntu packages
- Built for personal use and redistribution
- No warranty provided
- Use at your own risk
- The enhanced installer is designed to provide a complete Hyprland experience with curated applications

## Contributing

To contribute improvements:

1. Fork the repository
2. Make your changes
3. Test thoroughly
4. Submit a pull request

## Acknowledgments

- **Hyprland Team** - For the amazing compositor
- **JaKooLit** - For inspiration on package organization
- **All upstream projects** - For their excellent software

---



## 📋 Pending

See `IMPROVEMENTS_PROPOSAL` below for details on upcoming improvements.

---

# Improvements Proposal for Hyprland Installer

## 📋 Executive Summary

This document details proposed improvements for the Hyprland installer based on analysis of the JaKooLit repository and project needs.

---

## 🔍 Comparative Analysis

### ✅ What we have better than JaKooLit

1. **Full Non-Interactive Mode**
   - Fully automated installation without user intervention
   - Support for `--non-interactive` and `--quick`

2. **Dry-Run Mode**
   - Full simulation of installation without making changes
   - Useful for testing and debugging

3. **Post-Installation Verification System**
   - Automatic verification of Hyprland configuration
   - Validation of installed components
   - Detection of common issues

4. **Automatic Error Correction**
   - Automatic configuration sanitization
   - Old to new syntax conversion
   - Windowrules and layerrules correction

5. **Intelligent Wallpaper Bank System**
   - Automatic wallpaper selection
   - Integration with JaKooLit repository
   - Intelligent fallback

6. **Pre-flight Checks**
   - Disk space verification
   - Network connectivity verification
   - Prerequisite validation

7. **Detailed Logging**
   - Structured and easy-to-read logs
   - Installation statistics
   - Complete summary at the end

8. **Installation from .deb Packages**
   - Faster than source compilation
   - Faster than source compilation
- Cleaner package management

9. **Better UX with Whiptail**
- Graphical checklist for package selection
- Friendlier user interface

10. **Full Feature Set (Matches JaKooLit)**
   - **Uninstallation Script**: Complete cleanup with path backups
   - **GTK Themes**: Automatic Arc/Papirus installation
   - **SDDM**: Automatic installation and theming
   - **Input Group**: Automatic user permission management
   - **Wallpaper Manager**: Switch between Video (mpvpaper) and Static (swww)

---

### ⚠️ What JaKooLit has better

1. **Modular System**
   - Separate scripts in `install-scripts/`
   - Easier to maintain and extend
   - Code reuse

2. **Preset System**
   - `preset.sh` file for predefined configurations
   - Support for `--preset` argument
   - Fast installations with known configurations

   - Automatic detection of NVIDIA GPU
   - Modular scripts structure

5. **Centralized Tag System**
   - `hypr-tags.env` for centralized versions
   - Exports tags for child scripts
   - Easier version management

---

## 🎯 Improvements Proposal

### 🔴 HIGH Priority (Implement Immediately)





---

#### 3. Automatic NVIDIA Detection

**Problem:**
- Users with NVIDIA need special configuration
- Not automatically detected

**Solution:**
- Detect NVIDIA GPU using `lspci`
- Offer NVIDIA driver installation if detected
- Configure Hyprland to use NVIDIA

**Implementation:**
```bash
# Detect NVIDIA
if lspci | grep -i "nvidia" &>/dev/null; then
    nvidia_detected=true
    log "${INFO} NVIDIA GPU detected"
    # Offer driver installation
fi
```

**Benefits:**
- Better support for NVIDIA users
- Automatic configuration
- Fewer compatibility issues

---

### 🟡 MEDIUM Priority (Implement Soon)

#### 4. Modular System

**Problem:**
- All code is in one large file
- Difficult to maintain and extend

**Solution:**
- Refactor into modular scripts in `install-scripts/`
- Keep `install.sh` as main orchestrator
- Each module handles specific functionality

**Proposed Structure:**
```
install-scripts/
├── 00-dependencies.sh
├── 01-hypr-pkgs.sh
├── 02-pre-cleanup.sh
├── fonts.sh
├── waybar.sh
├── nvidia.sh
├── input-group.sh
└── ...
```

**Benefits:**
- More maintainable code
- Module reuse
- Easier testing

---

#### 5. Preset System

**Problem:**
- Users have to select many options manually
- No way to save favorite configurations

**Solution:**
- Create `preset-*.sh` files with predefined configurations
- Support for `--preset <name>` argument
- Common presets: `minimal`, `full`, `gaming`, `development`

**Example:**
```bash
# preset-minimal.sh
ESSENTIAL_ONLY=true
WOW_FACTOR=false
OPTIONAL=false
```

**Benefits:**
- Faster installations
- Reproducible configurations
- Better for advanced users

---

### 🟢 LOW Priority (Consider for Future)

#### 8. Centralized Tag System

**Problem:**
- Component versions are hardcoded
- Difficult to update

**Solution:**
- Create `hypr-tags.env` with all versions
- Export tags for child scripts
- Easy version updates

**Benefits:**
- Easier version management
- Centralized updates
- Better for maintenance

---

## 📊 Implementation Plan

### Phase 1: Critical (Now)


- [ ] Automatic NVIDIA Detection

### Phase 2: Important (Next 2 weeks)
- [ ] Modular System (refactoring)
- [ ] Preset System

### Phase 3: Improvements (Future)
- [ ] Centralized Tag System


---

## 🎯 Success Metrics


- **Uninstallation:** Functional script that removes everything correctly
- **NVIDIA:** Automatic detection and successful configuration
- **Modularity:** Code divided into reusable modules
- **Presets:** At least 3 common presets available

---

## 📝 Additional Notes

- All improvements must maintain compatibility with non-interactive mode
- Modular scripts must be able to run independently
- Presets must be easily extensible
- Documentation must be updated with each improvement

---

**Last update:** 2026-01-01
**Author:** Mariano Abad <weimaraner@gmail.com>
