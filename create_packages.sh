#!/bin/bash
set -e

PACKAGES_DIR="$HOME/hyprland-packages"
cd "$PACKAGES_DIR"

# Función para crear paquete
create_package() {
    local pkg_name=$1
    local version=$2
    local deps=$3
    local description=$4
    
    echo "=== Creando paquete $pkg_name ==="
    
    # Crear estructura
    rm -rf "$pkg_name"
    mkdir -p "$pkg_name/DEBIAN"
    mkdir -p "$pkg_name/usr/local/lib"
    mkdir -p "$pkg_name/usr/local/include"
    mkdir -p "$pkg_name/usr/local/lib/pkgconfig"
    mkdir -p "$pkg_name/usr/local/bin"
    
    # Control file
    cat > "$pkg_name/DEBIAN/control" << EOF
Package: $pkg_name
Version: $version-1
Section: libs
Priority: optional
Architecture: arm64
Depends: $deps
Maintainer: fx2 <fx2@localhost>
Description: $description
EOF
    
    # Scripts
    cat > "$pkg_name/DEBIAN/postinst" << 'POSTINST'
#!/bin/bash
set -e
ldconfig
POSTINST
    chmod +x "$pkg_name/DEBIAN/postinst"
    
    cat > "$pkg_name/DEBIAN/postrm" << 'POSTRM'
#!/bin/bash
set -e
ldconfig
POSTRM
    chmod +x "$pkg_name/DEBIAN/postrm"
    
    echo "✅ Estructura creada para $pkg_name"
}

# Crear todos los paquetes
create_package "libxkbcommon11" "1.11.0" "libc6 (>= 2.34), libx11-6, libxcb1, libwayland-client0" "xkbcommon library v1.11.0 for Hyprland"
create_package "libhyprutils10" "0.11.0" "libc6 (>= 2.34), libpixman-1-0" "Hyprland utilities library v0.11.0"
create_package "libhyprlang7" "0.6.7" "libc6 (>= 2.34), libhyprutils10 (>= 0.11.0)" "Hyprland configuration language library v0.6.7"
create_package "libhyprcursor13" "0.1.13" "libc6 (>= 2.34), libhyprlang7 (>= 0.6.7), libcairo2, libzip4" "Hyprland cursor library v0.1.13"
create_package "libhyprgraphics6" "0.1.6" "libc6 (>= 2.34), libhyprutils10 (>= 0.11.0)" "Hyprland graphics library v0.1.6"
create_package "libaquamarine9" "0.9.5" "libc6 (>= 2.34), libhyprutils10 (>= 0.11.0), libseat1, libinput10, libdrm2, libgbm1" "Aquamarine backend library v0.9.5"
create_package "libhyprwire2" "0.2.1" "libc6 (>= 2.34), libhyprutils10 (>= 0.11.0), libpugixml1v5" "Hyprwire IPC library v0.2.1"
create_package "hyprland" "0.53.0" "libc6 (>= 2.34), libhyprutils10 (>= 0.11.0), libhyprlang7 (>= 0.6.7), libhyprcursor13 (>= 0.1.13), libhyprgraphics6 (>= 0.1.6), libaquamarine9 (>= 0.9.5), libhyprwire2 (>= 0.2.1), libxkbcommon11 (>= 1.11.0), wayland-protocols" "Hyprland Wayland compositor v0.53.0"

echo ""
echo "✅ Estructuras creadas. Ahora copiando archivos..."
