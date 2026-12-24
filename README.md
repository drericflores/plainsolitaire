# Plain Solitaire

**DO NOT FOLLOW THE DEB AND INSTALL INSTRUCTIONS - ONLY THE ASSEMBLY CODE WAS PROVIDED**

**Free solitaire for Linux: Klondike, FreeCell and Spider on a flat 2D or tipped 3D table.**
Written in Plainasm, plain-English x86-64 assembly, with GTK 3 and Cairo.
Native, tiny (about 50 KB) and Wayland-ready.

![Platform](https://img.shields.io/badge/platform-Linux-informational)
![Language](https://img.shields.io/badge/language-Plainasm%20(x86--64)-blue)
![Price](https://img.shields.io/badge/price-free-brightgreen)

---

## The game

| | |
|---|---|
| **Klondike** | One, two or three card draw. The default is one card (easiest). |
| **FreeCell** | Eight columns and four free cells, with every card face up. |
| **Spider** | Two packs, ten columns. Play with one, two or four suits. |

- **Two views of the same table.** Switch at any time between a flat **2D** table and a **3D** table tipped back in perspective, with card thickness and shadows. Five tilt steps.
- **Menus:** Game, Game type, Difficulty, View, Help.
- **Numbered deals.** Every game has a number, so a deal can be replayed or shared.
- **Undo** up to 100 moves, and **Restart** the same deal.
- **Automatic finish.** When a game can be won, the cards fly up to the foundations.
- **Four table colours:** teal, green felt, blue and burgundy. Your choices are remembered.
- **Native and light.** Only GTK 3 and Cairo calls, no X11 calls, so it is Wayland-ready on Pop!_OS, COSMIC and GNOME.

## Install

### Debian package (Pop!_OS, Ubuntu, Debian)

```
./tools/make-deb.sh
sudo apt install ./dist/plainsolitaire_<version>_amd64.deb
```

Remove it with `sudo apt remove plainsolitaire`.

### Build from source

Needs `python3`, `nasm`, `gcc`, `libgtk-3-dev`, `libcairo2-dev` and the Plainasm compiler (`pasmc`).

```
./build.sh          # builds build/plainsolitaire
./install.sh        # adds it to the applications menu
```

## The code

Plain Solitaire is written entirely in **Plainasm**. Each source statement becomes exactly one x86-64 instruction, so the finished program is small and nothing is hidden.

```
begin function main
    copy 6 into result
    multiply result by 7
finish function
```

| Folder or file | What it holds |
|---|---|
| `src/core.pasm` | The game: piles, deals, move rules for all three games, undo and the win check. It does no drawing. |
| `src/draw.pasm` | The table: layouts, hit testing, card faces drawn as vector shapes, and the 2D and 3D views. In 3D each card is placed by a three-point fit of its projected corners, and mouse clicks use the exact inverse of the projection. |
| `src/plainsolitaire.pasm` | The window, menus, toolbar, keys, status bar, dialogs and saved settings. |
| `src/plainsolitaire.s` | The final x86-64 assembly (NASM syntax) that `pasmc` generates from the three files above. Linux only. |
| `tests/` | The rules tests, and a GUI test that drives the real window and checks pixels. |
| `tools/make-deb.sh` | Builds the Debian package. |

The build chain is:

```
src/*.pasm  →  pasmc  →  plainsolitaire.s  →  nasm  →  gcc (GTK 3, Cairo)  →  plainsolitaire
```

## Tests

```
tests/run-tests.sh      # rules for every game; prints "ok 0" when nothing fails
```

## Keys

| Key | Action |
|---|---|
| F2 | New game |
| F3 | Send every card that can go up to its foundation |
| F5 / F6 | 2D view / 3D view |
| Page Up / Page Down | Tip the 3D table back / bring it forward |
| Backspace or Ctrl+Z | Undo |
| Esc | Let go of a picked-up card |
| F1 | How to play |
| Ctrl+Q | Quit |

## Copyright and licence

- **Plainasm** (the assembly language, its compiler and its assembly code) is copyright **Anatolica Consulting LLC**.
- **Plain Solitaire is free.** It is freeware for the Linux community: use it and share it, unchanged, at no charge. It is not for sale, and it comes with no warranty.
- The rules of Klondike, FreeCell and Spider are traditional and belong to nobody. The program, its drawings and its text are original work.
- Full wording: [COPYRIGHT.md](COPYRIGHT.md).

Contact: **info@anatolicaconsulting.com**
