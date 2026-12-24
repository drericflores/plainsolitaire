# Plain Solitaire 0.2.0 - log (2026-12-22)

## Requests
1. Foundations to the left, stock and waste to the right.
2. Remove the "_" from the menu names.
3. A Game type menu: one, two and three cards (it was playing three, too hard for a beginner).
4. New game and Restart must clear everything and show a fresh board.
5. About must say nothing about any other company; it is a Linux game. Use icon/LillySolitaire.png.

## Findings
* Request 4 was a real bug: deal() cleared slots 0..831 (the cards) but the counts, the down-counts, the score and the move count
  live in slots 832..859, so the waste pile, the foundations, the score and the moves survived a new deal. Fixed (clears 0..859).
* The "_" were literal characters in the menu labels (GTK treats them as mnemonics only with a different call).

## Changes
Layout in draw.pasm (pile_x, card_x); Game type menu and radio handling in plainsolitaire.pasm (changing type = new game after confirmation;
declining puts the radio back); default draw is now 1; settings keep the type; About, rules text, README and install script rewritten;
icon is icon/LillySolitaire.png (About logo, window icon, menu entry).

## Checks run
* Rules test: `ok 0`, now including a new reset test (waste, foundation, score, moves, undo list and stock all reset by a new deal; two-card draw).
* GUI test: 10/10 pixel checks with the new layout.
* Screenshots looked at: new layout, Game and Game type menus without underscores, the confirmation dialog, and the clean new board in three-card mode.

## Not checked
The real LillySolitaire.png (it is in your icon/ folder, not in my workspace; a stand-in image was used for the screen tests), the installed menu entry, real Pop!_OS / COSMIC.
