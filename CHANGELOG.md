# Changelog

## 0.3.2 - 2026-12-22
* Debian package: tools/make-deb.sh builds dist/plainsolitaire_0.3.2_amd64.deb. README states the Plainasm copyright and that the game is free.

## 0.3.1 - 2026-12-22
* Menus are now Game, Game type, Difficulty, View, Help. Automatic finish animation and COPYRIGHT.md added (these were sent earlier under the name 0.3.0).

## 0.3.0 - 2026-12-22
* New Game type menu: Klondike, FreeCell and Spider. The Difficulty menu follows the chosen game (Klondike one/two/three cards, Spider one/two/four suits). Menus: Game, Game type, Difficulty, View, Help. Your choice is remembered.
* FreeCell: eight columns, four free cells, foundations on the left; moving several cards at once is limited by free cells and empty columns, as in the real game.
* Spider: two packs, ten columns, the stock deals one card to every column, a full King-to-Ace run of one suit leaves the table.
* Each game has its own layout in 2D and 3D, its own status line and its own F1 rules text.
* Automatic finish: when everything is face up and in order (Klondike, FreeCell) the cards fly up to the foundations one by one. A finished Spider run flies to the top row.
* Copyright: COPYRIGHT.md added (freeware for the Linux community; Anatolica Consulting LLC; info@anatolicaconsulting.com). About box updated.
* Game 21 (Twenty-One) is not in yet.

## 0.2.2 - 2026-12-22
* Card faces: the number of pips now always matches the rank (a leftover-byte bug drew extra pips on some cards). All 52 cards were drawn on a sheet and checked: PLAINSOLITAIRE_SHEET=1 shows the whole pack.
* About: the logo is scaled to 96 x 96 pixels.

## 0.2.1 - 2026-12-22
* install.sh always rebuilds (0.2.0 kept an old build/plainsolitaire from 0.1.0, so the new version did not appear).
* The window title shows the version number.

## 0.2.0 - 2026-12-22
* New game and Restart now leave nothing of the old game behind. Cause: a deal cleared the cards but not the waste pile, the foundations, the score or the move count. Tests added.
* Difficulty menu (called Game type in 0.2.x): one card (easiest, now the default), two cards, three cards. Choosing a type starts a new game (asks first when a game is in progress).
* Layout: the four foundations are on the left, the waste and stock on the right. With two or three cards drawn, the newest waste card is on the right and the earlier ones peek out to its left.
* Menu names no longer start with an underscore (Game, Game type, View, Help).
* About and help texts rewritten: a Linux game, nothing about any other product. The icon is icon/LillySolitaire.png only (the generated icons and the icon script are gone).

## 0.1.0 - 2026-12-22
First release.
* Klondike, draw one or draw three, scoring, 100-step undo, win detection, numbered deals.
* 2D view and 3D view (five tilt steps), switchable by menu, toolbar or F5 / F6.
* Four table colours; view, tilt, draw mode and colour remembered.
* Click to pick up and place, double-click or right-click to a foundation, F3 moves every card that can go up.
* Suits drawn as shapes (no font needed); original icon; Pop!_OS menu entry with `install.sh`.
* Tests: rules (`tests/run-tests.sh`) and a pixel-checking GUI test (`tests/gui_test.py`).
