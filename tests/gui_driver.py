import sys, time, subprocess, os
from Xlib import X, display, XK
from Xlib.ext import xtest
d = display.Display(__import__('os').environ.get('DISPLAY', ':77'))
def key(name, shift=False):
    ks = XK.string_to_keysym(name); kc = d.keysym_to_keycode(ks)
    xtest.fake_input(d, X.KeyPress, kc); xtest.fake_input(d, X.KeyRelease, kc); d.sync(); time.sleep(0.4)
def click(x, y, button=1, double=False):
    xtest.fake_input(d, X.MotionNotify, x=x, y=y); d.sync(); time.sleep(0.1)
    for _ in range(2 if double else 1):
        xtest.fake_input(d, X.ButtonPress, button); xtest.fake_input(d, X.ButtonRelease, button); d.sync(); time.sleep(0.08)
    time.sleep(0.4)
def shot(path): subprocess.run(['import','-window','root',path])
