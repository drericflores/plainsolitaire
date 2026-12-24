<div align="center">

# 🂡 Plain Solitaire

### Free solitaire for Linux: Klondike, FreeCell and Spider on a flat 2D or tipped 3D table.

Native, tiny (about 50 KB) and Wayland-ready.

![Platform](https://img.shields.io/badge/platform-Linux-informational)
![Architecture](https://img.shields.io/badge/arch-x86--64-blue)
![Price](https://img.shields.io/badge/price-free-brightgreen)

</div>

---

A classic card game for the Linux community, free of charge. Plain Solitaire is a native Linux program built with GTK 3 and Cairo. It starts instantly, uses very little memory and runs on Pop!_OS, Ubuntu, Debian and other GTK 3 desktops, including Wayland sessions.

## The games

| Game | What it is |
|---|---|
| **Klondike** | The classic. One, two or three card draw; one card is the default (easiest). |
| **FreeCell** | Eight columns and four free cells, with every card face up. |
| **Spider** | Two packs, ten columns. Play with one, two or four suits. |

## Features

- **Two views of the same table.** Switch at any time between a flat **2D** table and a **3D** table tipped back in perspective, with card thickness and shadows (five tilt steps).
- **Numbered deals.** Every game has a number, so a deal can be replayed or shared.
- **Undo** up to 100 moves, and **Restart** the same deal.
- **Automatic finish.** When a game can be won, the cards fly up to the foundations.
- **Four table colours:** teal, green felt, blue and burgundy. Your choices are remembered.
- **Menus:** Game, Game type, Difficulty, View and Help, with the rules of each game one key away (F1).
- **Light and native.** No web browser, no account, no internet connection.

## Install

Download the Debian package from the link provided by Anatolica Consulting LLC, then:

```bash
sudo apt install ./plainsolitaire_0.3.4_amd64.deb
```

Start **Plain Solitaire** from your applications menu (press Super and type *Plain Solitaire*).
To remove it: `sudo apt remove plainsolitaire`.

## How to play

Click a card to pick it up (a run of cards comes with it, outlined in yellow), then click where it should go.
Double-click or right-click sends a card to its foundation. Click the stock to turn cards over or, in Spider, to deal a new row.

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

- **Plainasm**, its source code and its assembly code are copyright **Anatolica Consulting LLC**. The source code is not distributed.
- **Plain Solitaire is free.** The game is freeware for the Linux community: use it and share it, unchanged, at no charge. It is not for sale, and it comes with no warranty.
- The rules of Klondike, FreeCell and Spider are traditional and belong to nobody.

**Contact:** info@anatolicaconsulting.com
