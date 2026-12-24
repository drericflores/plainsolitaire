#!/bin/bash
# ---Start---
# Build the Debian package  dist/plainsolitaire_<version>_amd64.deb  (Pop!_OS, Ubuntu, Debian).
#   ./tools/make-deb.sh
# Needs the same things as build.sh, plus dpkg-deb (package dpkg-dev is not needed).
# The package contains the program, your icon/LillySolitaire.png, the menu entry and COPYRIGHT.md.
set -e
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
version="$(sed -n 's/^# Plain Solitaire \([0-9.]*\).*/\1/p' README.md | head -1)"
[ -n "$version" ] || { echo "Cannot read the version from README.md"; exit 1; }
icon="$root/icon/LillySolitaire.png"
[ -f "$icon" ] || { echo "Missing icon/LillySolitaire.png"; exit 1; }
command -v dpkg-deb >/dev/null || { echo "dpkg-deb not found (this works on Debian, Ubuntu and Pop!_OS)."; exit 1; }
if [ -z "$BIN" ]; then rm -rf build; ./build.sh; BIN="$root/build/plainsolitaire"; fi
[ -x "$BIN" ] || { echo "No program at $BIN"; exit 1; }

pkg="$root/dist/plainsolitaire_${version}_amd64"
rm -rf "$pkg"
lib="$pkg/usr/lib/plainsolitaire"
install -d "$lib/bin" "$lib/icon" "$pkg/usr/bin" "$pkg/usr/share/applications" \
           "$pkg/usr/share/doc/plainsolitaire" "$pkg/usr/share/pixmaps" "$pkg/DEBIAN"
install -m 755 "$BIN" "$lib/bin/plainsolitaire"
strip --strip-unneeded "$lib/bin/plainsolitaire" 2>/dev/null || true
# the game looks for ../icon/LillySolitaire.png next to its program
install -m 644 "$icon" "$lib/icon/LillySolitaire.png"
install -m 644 "$icon" "$pkg/usr/share/pixmaps/plainsolitaire.png"
size="$(python3 -c "import struct,sys;d=open(sys.argv[1],'rb').read(24);print('%dx%d'%struct.unpack('>II',d[16:24]))" "$icon")"
install -d "$pkg/usr/share/icons/hicolor/$size/apps"
install -m 644 "$icon" "$pkg/usr/share/icons/hicolor/$size/apps/plainsolitaire.png"
cat > "$pkg/usr/bin/plainsolitaire" <<'LAUNCH'
#!/bin/sh
exec /usr/lib/plainsolitaire/bin/plainsolitaire "$@"
LAUNCH
chmod 755 "$pkg/usr/bin/plainsolitaire"
cat > "$pkg/usr/share/applications/plainsolitaire.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Version=1.0
Name=Plain Solitaire
GenericName=Card Game
Comment=Klondike, FreeCell and Spider with a flat 2D table and a tipped 3D table
Exec=plainsolitaire
Icon=plainsolitaire
Terminal=false
Categories=Game;CardGame;
StartupNotify=true
StartupWMClass=plainsolitaire
Keywords=solitaire;klondike;freecell;spider;cards;patience;3d;
DESKTOP
install -m 644 COPYRIGHT.md "$pkg/usr/share/doc/plainsolitaire/copyright"
install -m 644 README.md "$pkg/usr/share/doc/plainsolitaire/README.md"
gzip -9n -c CHANGELOG.md > "$pkg/usr/share/doc/plainsolitaire/changelog.gz"
chmod 644 "$pkg/usr/share/doc/plainsolitaire/changelog.gz"
kb="$(du -sk "$pkg/usr" | cut -f1)"
cat > "$pkg/DEBIAN/control" <<CONTROL
Package: plainsolitaire
Version: $version
Section: games
Priority: optional
Architecture: amd64
Depends: libc6, libgtk-3-0, libcairo2, libglib2.0-0, libgdk-pixbuf-2.0-0
Installed-Size: $kb
Maintainer: Anatolica Consulting LLC <info@anatolicaconsulting.com>
Homepage: https://www.anatolicaconsulting.com
Description: Solitaire card games for Linux: Klondike, FreeCell and Spider
 A flat 2D table and a tipped 3D table. Free for the Linux community.
 Written in Plainasm (copyright Anatolica Consulting LLC) with GTK 3 and Cairo.
CONTROL
chmod -R go-w "$pkg"
dpkg-deb --root-owner-group --build "$pkg" "$root/dist/plainsolitaire_${version}_amd64.deb" >/dev/null
rm -rf "$pkg"
echo "Built: $root/dist/plainsolitaire_${version}_amd64.deb"
echo "Install:  sudo apt install $root/dist/plainsolitaire_${version}_amd64.deb"
echo "Remove:   sudo apt remove plainsolitaire"
# ---End---
