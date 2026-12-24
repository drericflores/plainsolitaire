#!/usr/bin/env python3
"""GUI test under Xvfb.  Usage: tests/gui_test.py /path/to/plainsolitaire   (needs Xvfb, python3-xlib, ImageMagick `import`, PIL)
Plays game 2 (a known deal) and checks pixels: stock draw, pick up, move, undo, and the 3D view."""
import os, sys, subprocess, time, tempfile
from PIL import Image
exe = sys.argv[1]
disp = ":79"
os.environ["DISPLAY"] = disp
cfg = tempfile.mkdtemp()
xv = subprocess.Popen(["Xvfb", disp, "-screen", "0", "1280x960x24"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
time.sleep(1.2)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gui_driver import key, click, shot
env = dict(os.environ, XDG_CONFIG_HOME=cfg, PLAINSOLITAIRE_GAME="2")
app = subprocess.Popen([exe], env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
time.sleep(2.5)
fails = 0
def check(name, ok):
    global fails
    print(("PASS " if ok else "FAIL ") + name)
    if not ok: fails += 1
def near(p, c, tol=14): return all(abs(p[i]-c[i]) <= tol for i in range(3))
CREAM, BLUE, YELLOW = (251, 248, 240), (31, 61, 148), (255, 219, 38)
def grab(path):
    shot(path); return Image.open(path).convert("RGB")
tmp = tempfile.mkdtemp()
im = grab(tmp + "/a.png")
# find the stock card (the top-left blue back) to learn the scale and offset
xs = [(x, y) for y in range(60, 400) for x in range(0, 1100) if near(im.getpixel((x, y)), BLUE, 6)]
y0 = min(p[1] for p in xs)
row = [x for (x, y) in xs if y == y0 + 20]
x0 = min(row)
w = max(row) - x0 + 1
s = w / 110.0
ox, oy = x0 - 835 * s, y0 - 20 * s
T = lambda x, y: (int(ox + x * s), int(oy + y * s))
print("scale %.3f origin %.1f,%.1f" % (s, ox, oy))
check("2D: stock shows a card back", near(im.getpixel(T(890, 90)), BLUE, 30))
check("2D: waste slot is empty at the start", not near(im.getpixel(T(708, 100)), CREAM))
click(*T(890, 97))
im = grab(tmp + "/b.png")
check("2D: clicking the stock puts a face-up card on the waste", near(im.getpixel(T(708, 100)), CREAM, 12))
key("BackSpace")
im = grab(tmp + "/c.png")
check("undo takes the drawn cards back", not near(im.getpixel(T(708, 100)), CREAM))
def column_bottom(img, tx):
    x = T(tx, 0)[0]
    return max([y for y in range(70, 760) if near(img.getpixel((x, y)), CREAM, 8)] or [0])
bottom_before = column_bottom(im, 790)
click(*T(890, 354))
im = grab(tmp + "/d.png")
yellow = sum(1 for dx in range(-70, 70, 2) for dy in range(-90, 90, 2) if near(im.getpixel((T(890, 354)[0] + dx, T(890, 354)[1] + dy)), YELLOW, 20))
check("picking up a card shows the yellow outline", yellow > 10)
click(*T(755, 330))
im = grab(tmp + "/e.png")
gain = column_bottom(im, 790) - bottom_before
check("moving 7 of diamonds onto 8 of clubs: the column grows by one card step (%d px)" % gain, abs(gain - 30 * s) <= 4)
key("BackSpace")
im = grab(tmp + "/f.png")
check("undo puts the column back", column_bottom(im, 790) == bottom_before)
key("F6")
im3 = grab(tmp + "/g.png")
diff = sum(1 for x in range(0, 1100, 7) for y in range(70, 700, 7) if im.getpixel((x, y)) != im3.getpixel((x, y)))
check("F6 switches to a visibly different 3D table", diff > 500)
before = grab(tmp + "/h.png")
key("Prior")
after = grab(tmp + "/i.png")
d2 = sum(1 for x in range(0, 1100, 7) for y in range(70, 700, 7) if before.getpixel((x, y)) != after.getpixel((x, y)))
check("Page Up tilts the 3D table", d2 > 300)
key("F5")
im2 = grab(tmp + "/j.png")
d3 = sum(1 for x in range(0, 1100, 7) for y in range(70, 700, 7) if im2.getpixel((x, y)) != im3.getpixel((x, y)))
check("F5 returns to the flat 2D table", d3 > 500)
app.terminate(); xv.terminate()
print("failures:", fails)
sys.exit(1 if fails else 0)
