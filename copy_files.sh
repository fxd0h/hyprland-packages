#!/bin/bash
set -e

echo "=== Copiando archivos instalados ==="

# xkbcommon
echo "1. libxkbcommon11..."
sudo cp -a /usr/local/lib/aarch64-linux-gnu/libxkbcommon*.so* libxkbcommon11/usr/local/lib/ 2>/dev/null || true
sudo cp -a /usr/local/lib/aarch64-linux-gnu/pkgconfig/xkbcommon*.pc libxkbcommon11/usr/local/lib/pkgconfig/ 2>/dev/null || true

# hyprutils
echo "2. libhyprutils10..."
sudo cp -a /usr/local/lib/libhyprutils.so* libhyprutils10/usr/local/lib/ 2>/dev/null || true
sudo cp -a /usr/local/include/hyprutils libhyprutils10/usr/local/include/ 2>/dev/null || true
sudo cp -a /usr/local/lib/pkgconfig/hyprutils.pc libhyprutils10/usr/local/lib/pkgconfig/ 2>/dev/null || true

# hyprlang
echo "3. libhyprlang7..."
sudo cp -a /usr/local/lib/libhyprlang.so* libhyprlang7/usr/local/lib/ 2>/dev/null || true
sudo cp -a /usr/local/include/hyprlang.hpp libhyprlang7/usr/local/include/ 2>/dev/null || true
sudo cp -a /usr/local/lib/pkgconfig/hyprlang.pc libhyprlang7/usr/local/lib/pkgconfig/ 2>/dev/null || true

# hyprcursor
echo "4. libhyprcursor13..."
sudo cp -a /usr/local/lib/libhyprcursor.so* libhyprcursor13/usr/local/lib/ 2>/dev/null || true
sudo cp -a /usr/local/include/hyprcursor* libhyprcursor13/usr/local/include/ 2>/dev/null || true
sudo cp -a /usr/local/lib/pkgconfig/hyprcursor.pc libhyprcursor13/usr/local/lib/pkgconfig/ 2>/dev/null || true
sudo cp -a /usr/local/bin/hyprcursor-util libhyprcursor13/usr/local/bin/ 2>/dev/null || true

# hyprgraphics
echo "5. libhyprgraphics6..."
sudo cp -a /usr/local/lib/libhyprgraphics.so* libhyprgraphics6/usr/local/lib/ 2>/dev/null || true
sudo cp -a /usr/local/include/hyprgraphics libhyprgraphics6/usr/local/include/ 2>/dev/null || true
sudo cp -a /usr/local/lib/pkgconfig/hyprgraphics.pc libhyprgraphics6/usr/local/lib/pkgconfig/ 2>/dev/null || true

# aquamarine
echo "6. libaquamarine9..."
sudo cp -a /usr/local/lib/libaquamarine.so* libaquamarine9/usr/local/lib/ 2>/dev/null || true
sudo cp -a /usr/local/include/aquamarine libaquamarine9/usr/local/include/ 2>/dev/null || true
sudo cp -a /usr/local/lib/pkgconfig/aquamarine.pc libaquamarine9/usr/local/lib/pkgconfig/ 2>/dev/null || true

# hyprwire
echo "7. libhyprwire2..."
sudo cp -a /usr/local/lib/libhyprwire.so* libhyprwire2/usr/local/lib/ 2>/dev/null || true
sudo cp -a /usr/local/include/hyprwire libhyprwire2/usr/local/include/ 2>/dev/null || true
sudo cp -a /usr/local/lib/pkgconfig/hyprwire.pc libhyprwire2/usr/local/lib/pkgconfig/ 2>/dev/null || true

# hyprland
echo "8. hyprland..."
sudo cp -a /usr/local/bin/Hyprland /usr/local/bin/hyprctl /usr/local/bin/hyprpm hyprland/usr/local/bin/ 2>/dev/null || true
sudo cp -a /usr/local/include/hyprland hyprland/usr/local/include/ 2>/dev/null || true

echo "✅ Archivos copiados"
