#!/bin/bash
# ---Start---
# Build Plain Solitaire.  It is written in Plainasm, so this needs the plainasm folder:
# by default the sibling folder ../plainasm, or set PLAINASM=/path/to/plainasm
# Needs: python3 nasm gcc libgtk-3-dev
set -e
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLAINASM="${PLAINASM:-$root/../plainasm}"
# The icon is part of the program: refuse to build without it.
for f in LillySolitaire.png; do
    if [ ! -f "$root/icon/$f" ]; then echo "Missing icon/$f - the icon folder is part of Plain Solitaire."; exit 1; fi
done
if [ ! -f "$PLAINASM/pasm-build.sh" ]; then
    echo "Cannot find Plainasm at $PLAINASM"
    echo "Keep the plainasm folder next to this one, or run:  PLAINASM=/path/to/plainasm ./build.sh"
    exit 1
fi
"$PLAINASM/pasm-build.sh" "$root/src/plainsolitaire.pasm" "$root/build" gtk+-3.0 cairo
echo "Run it with:  $root/build/plainsolitaire"
# ---End---
