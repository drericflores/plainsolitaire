# Plain Solitaire 0.2.2 - log (2026-12-22)
Requests: card numbers did not match the graphics; the About logo was too large.
Cause 1: draw_pips read a byte into a register without clearing the upper bits, so the end of the pip list was missed and extra pips were drawn.
Fix 1: mask the byte (bit-and with 255). Checked by drawing the full pack (PLAINSOLITAIRE_SHEET=1): A..10 show 1..10 pips, J Q K show a framed letter, in all four suits.
Fix 2: the About logo is loaded with gdk_pixbuf_new_from_file_at_scale at 96 x 96.
Not checked: the About dialog with the real LillySolitaire.png; the court cards are letters in a frame, not portraits.
