# Plain Solitaire 0.1.0 - log (2026-12-22)

## Request
Analyse the attached Big Solitaires disassembly and produce equivalent Plainasm code for a solitaire, with a 2D and a 3D view,
adapted to Linux (Pop!_OS), not a Windows look.

## Finding about the attachment
`BigSolitairesPortable_1.4_English.paf.exe` disassembly: 8,384 lines, one 32-bit `.text` section 0x401000-0x407390 (about 26 KB),
940 calls, the NSIS first-header check (`0xdeadbeef` followed by "Null" from "NullsoftInst"), no drawing, no card logic.
It is the installer wrapper; the game is in the compressed payload. Nothing to translate. An original program was written.

## What was built
Klondike with shared rules (core.pasm), a shared table in 1000 x 870 units (draw.pasm), a flat 2D view and a perspective 3D view,
GTK 3 menus, toolbar, status bar, keys, saved settings.

## Checks that were run
* Rules test (tests/core_test.pasm): every card once after a deal, 24 in stock and 1..7 in columns, draw three, undo, recycle,
  legal and illegal moves (colour, rank, empty column, foundation order, runs, face-down cards), flip and score, undo after a move,
  stock is never a destination, auto-up, win. Result: `ok 0` (no failures).
* GUI test (tests/gui_test.py) under Xvfb: 10 pixel checks, 0 failures. Screenshots of 2D and 3D were looked at.
* The 3D click mapping was checked by clicking a projected card and moving it.

## Not checked
Real Pop!_OS / COSMIC / Wayland session, the `pkg-config` build path, the installed menu entry, high-DPI scaling, key repeat,
play on a touch screen, a full game to the end by hand (win dialog was not seen on screen; win detection is covered by the rules test).

## Compiler notes (kept for next time)
* `N bytes at X` needs a register for X; a space name is loaded into scratch-1 first.
* Negative decimal literals are accepted in calls (`-0.5`).
* Libm/cairo calls take decimal arguments straight from decimal variables or float registers.
* `divide` takes a register divisor, never a literal.
