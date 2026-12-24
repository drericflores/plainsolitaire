#!/bin/bash
# ---Start---
# Start Plain Solitaire, rebuilding first when the source has changed (this is what the menu launcher runs).
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
root="$(pwd)"
plainasm="${PLAINASM:-$root/../plainasm}"
stamp="$( { cat src/*.pasm build.sh
            cat "$plainasm"/compiler/*.py "$plainasm"/signatures/*.sig "$plainasm"/pasm-build.sh 2>/dev/null; } | cksum | cut -d' ' -f1,2)"
if [ ! -x build/plainsolitaire ] || [ "$(cat build/.stamp 2>/dev/null)" != "$stamp" ]; then
    command -v notify-send >/dev/null && notify-send -i "$root/icon/LillySolitaire.png" "Plain Solitaire" "Building the latest version..." 2>/dev/null
    ./build.sh >/tmp/plainsolitaire-build.log 2>&1 || { cat /tmp/plainsolitaire-build.log >&2
        command -v notify-send >/dev/null && notify-send -i "$root/icon/LillySolitaire.png" "Plain Solitaire" "The build failed; see /tmp/plainsolitaire-build.log" 2>/dev/null; exit 1; }
    echo "$stamp" > build/.stamp
fi
exec build/plainsolitaire "$@"
# ---End---
