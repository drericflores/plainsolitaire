#!/bin/bash
# ---Start---
# Put Plain Solitaire in your applications menu (Pop!_OS / COSMIC / GNOME), with its icon.
#   ./install.sh            build, then install or refresh the menu entry and icons
#   ./install.sh --remove   take it out of the menu again
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
root="$(pwd)"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
apps="$data/applications"
icons="$data/icons/hicolor"
desktop="$apps/plainsolitaire.desktop"
refresh() {
    update-desktop-database "$apps" 2>/dev/null
    gtk-update-icon-cache -f -t "$icons" 2>/dev/null
}
if [ "$1" = "--remove" ]; then
    rm -f "$desktop"
    for size in 16 22 24 32 48 64 96 128 192 256 512; do rm -f "$icons/${size}x${size}/apps/plainsolitaire.png"; done
    refresh; echo "Plain Solitaire removed from the menu."; exit 0
fi
# Always rebuild: an old build/plainsolitaire from an earlier version must never be kept.
rm -rf "$root/build"
./build.sh || exit 1
[ -f "$root/icon/LillySolitaire.png" ] || { echo "Missing icon/LillySolitaire.png"; exit 1; }
# Only icon/LillySolitaire.png may represent Plain Solitaire: remove every older copy first (0.1.0 installed other sizes).
for size in 16 22 24 32 48 64 96 128 192 256 512; do rm -f "$icons/${size}x${size}/apps/plainsolitaire.png"; done
mkdir -p "$apps"
# The file name matches the program's application id (plainsolitaire), so Wayland shows the right icon and name.
cat > "$desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Version=1.0
Name=Plain Solitaire
GenericName=Card Game
Comment=Solitaire with a flat 2D table and a tipped 3D table
Exec="$root/launch.sh"
Icon=$root/icon/LillySolitaire.png
Terminal=false
Categories=Game;CardGame;
StartupNotify=true
StartupWMClass=plainsolitaire
Keywords=solitaire;klondike;cards;patience;3d;
DESKTOP
chmod 644 "$desktop"
command -v desktop-file-validate >/dev/null && desktop-file-validate "$desktop"
refresh
echo "Plain Solitaire is now in your applications menu (press Super and type Plain Solitaire)."
# ---End---
