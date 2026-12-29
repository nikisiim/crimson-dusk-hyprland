#!/usr/bin/env python3
# spotify-zoom.py big|small : presses Ctrl+0 (then Ctrl+plus four times when big) in Spotify, whatever window is active.
# X11 sends keys to the focused X11 window, so Spotify gets that focus for a moment and it is then given back.
# shortcut: typing in another X11 app in that fraction of a second reaches Spotify instead.
import ctypes as C, re, subprocess, sys, time

def xprop(*a): return subprocess.run(["xprop", *a], capture_output=True, text=True).stdout
ids = re.findall(r"0x[0-9a-f]+", xprop("-root", "_NET_CLIENT_LIST"))
win = next((int(i, 16) for i in ids if '"spotify"' in xprop("-id", i, "WM_CLASS").lower()), None)
if not win: sys.exit(1)

class Key(C.Structure):
    _fields_ = [("type", C.c_int), ("serial", C.c_ulong), ("send_event", C.c_int), ("display", C.c_void_p),
                ("window", C.c_ulong), ("root", C.c_ulong), ("subwindow", C.c_ulong), ("time", C.c_ulong),
                ("x", C.c_int), ("y", C.c_int), ("x_root", C.c_int), ("y_root", C.c_int),
                ("state", C.c_uint), ("keycode", C.c_uint), ("same_screen", C.c_int)]
class Event(C.Union):
    _fields_ = [("key", Key), ("pad", C.c_long * 24)]

x = C.CDLL("libX11.so.6")
x.XOpenDisplay.restype = C.c_void_p
x.XDefaultRootWindow.argtypes = [C.c_void_p]; x.XDefaultRootWindow.restype = C.c_ulong
x.XStringToKeysym.restype = C.c_ulong
x.XKeysymToKeycode.argtypes = [C.c_void_p, C.c_ulong]; x.XKeysymToKeycode.restype = C.c_ubyte
x.XSendEvent.argtypes = [C.c_void_p, C.c_ulong, C.c_int, C.c_long, C.c_void_p]
x.XFlush.argtypes = [C.c_void_p]
d = x.XOpenDisplay(None)
if not d: sys.exit(1)
x.XGetInputFocus.argtypes = [C.c_void_p, C.POINTER(C.c_ulong), C.POINTER(C.c_int)]
x.XSetInputFocus.argtypes = [C.c_void_p, C.c_ulong, C.c_int, C.c_ulong]
x.XSync.argtypes = [C.c_void_p, C.c_int]
old, revert = C.c_ulong(), C.c_int()
x.XGetInputFocus(d, C.byref(old), C.byref(revert))
x.XSetInputFocus(d, win, 2, 0); x.XSync(d, 0); time.sleep(0.05)
for name in ["0"] + ["plus"] * (4 if sys.argv[1:] == ["big"] else 0):
    code = x.XKeysymToKeycode(d, x.XStringToKeysym(name.encode()))
    for kind, mask in ((2, 1), (3, 2)):    # press, release
        e = Event()
        e.key = Key(type=kind, display=d, window=win, root=x.XDefaultRootWindow(d), state=4, keycode=code, same_screen=1)
        x.XSendEvent(d, win, 1, mask, C.byref(e))
    x.XFlush(d)
    time.sleep(0.06)
x.XSetInputFocus(d, old.value, revert.value, 0); x.XSync(d, 0)
