#!/usr/bin/env python3
# The autotest's helper on Linux (X11 and XWayland): another program with a window of its own, that also presses real keys. The game
# writes "<n> <command> end" into gmdesktopinput_autotest_req.txt in its save folder, this answers "<n> ok ... end" in
# gmdesktopinput_autotest_res.txt. It clicks and types only in the game's window and in its own.
# Needs python3 with GTK 3 (python3-gi, gir1.2-gtk-3.0) and libXtst.so.6. It moves the real mouse pointer.
import argparse, ctypes, glob, os, re, subprocess, time
import gi
gi.require_version('Gtk', '3.0')
gi.require_version('Gdk', '3.0')
from gi.repository import Gtk, Gdk

ap = argparse.ArgumentParser()
ap.add_argument('--save', default=os.path.expanduser('~/.config/GMDesktopInput'))
ap.add_argument('--minutes', type=float, default=10)
# inside a nested Wayland shell: the window is on the nested display, mouse and keys go through the outer one, where the nested monitor is
# a window at this place
ap.add_argument('--outer', default='')
ap.add_argument('--outer-x', type=int, default=0)
ap.add_argument('--outer-y', type=int, default=0)
A = ap.parse_args()
os.makedirs(A.save, exist_ok=True)
REQ, RES = (os.path.join(A.save, 'gmdesktopinput_autotest_%s.txt' % n) for n in ('req', 'res'))

X = ctypes.CDLL('libX11.so.6'); T = ctypes.CDLL('libXtst.so.6')
X.XOpenDisplay.restype = ctypes.c_void_p; X.XOpenDisplay.argtypes = [ctypes.c_char_p]
D = ctypes.c_void_p(X.XOpenDisplay(A.outer.encode() if A.outer else None))
X.XKeysymToKeycode.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
X.XFlush.argtypes = [ctypes.c_void_p]
T.XTestFakeMotionEvent.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_ulong]
T.XTestFakeButtonEvent.argtypes = [ctypes.c_void_p, ctypes.c_uint, ctypes.c_int, ctypes.c_ulong]
T.XTestFakeKeyEvent.argtypes = [ctypes.c_void_p, ctypes.c_uint, ctypes.c_int, ctypes.c_ulong]
F8, F9, SHIFT, CTRL, ALT = 0xffc5, 0xffc6, 0xffe1, 0xffe3, 0xffe9

def pump(ms):
    end = time.monotonic() + ms / 1000
    while time.monotonic() < end:
        while Gtk.events_pending(): Gtk.main_iteration()
        time.sleep(0.004)
def key(sym, down): T.XTestFakeKeyEvent(D, X.XKeysymToKeycode(D, sym), 1 if down else 0, 0); X.XFlush(D)
def cmd(*a): return subprocess.run(a, capture_output=True, text=True).stdout
def ours(w):
    """Somebody may be using this desktop: click and type only where the game or this helper is"""
    return any('"%s"' % n in cmd('xprop', '-id', w, 'WM_NAME') for n in ('GMDesktopInput', 'GMDesktopInput helper'))
def in_front():
    m = re.search(r'0x[0-9a-f]+', cmd('xprop', '-root', '_NET_ACTIVE_WINDOW'))
    return bool(m) and ours(m.group(0))
def ours_at(x, y):
    for w in reversed(re.findall(r'0x[0-9a-f]+', cmd('xprop', '-root', '_NET_CLIENT_LIST_STACKING'))):
        i = cmd('xwininfo', '-id', w)
        g = [re.search(k + r':\s+(-?\d+)', i) for k in ('Absolute upper-left X', 'Absolute upper-left Y', 'Width', 'Height')]
        if 'IsViewable' not in i or None in g: continue
        a, b, c, d = (int(m.group(1)) for m in g)
        if a <= x < a + c and b <= y < b + d: return ours(w)
    return False
def click(x, y):
    if not ours_at(x, y): return 'no another-window-covers-the-game'
    T.XTestFakeMotionEvent(D, -1, x + A.outer_x, y + A.outer_y, 0); X.XFlush(D); pump(80)
    T.XTestFakeButtonEvent(D, 1, 1, 0); X.XFlush(D); pump(60); T.XTestFakeButtonEvent(D, 1, 0, 0); X.XFlush(D); pump(250)
    return 'ok'

css = Gtk.CssProvider(); css.load_from_data(b'#help { background: rgb(255,165,0); }')
Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), css, 800)
wins, got, last = {}, [], None
def show(p, frame):
    """Two windows, with and without the system's frame: GTK can't change a shown one"""
    global last
    for f, w in wins.items():
        if f != frame: w.hide()
    w = wins.get(frame)
    if not w:
        w = wins[frame] = Gtk.Window(title='GMDesktopInput helper', name='help', decorated=frame)
        w.add_events(Gdk.EventMask.KEY_PRESS_MASK)
        w.connect('key-press-event', lambda w, e: got.append(1) or True)
        w.connect('delete-event', lambda w, e: True)
    last = w
    x, y, ww, h = p
    if not w.get_realized(): w.set_default_size(ww, h); w.move(x, y)
    w.show_all(); w.set_keep_above(True); pump(400)
    w.resize(ww, h); w.move(x, y); pump(500)
    r = w.get_window().get_frame_extents()
    s = w.get_scale_factor()
    return 'ok %d %d %d %d' % (r.x * s, r.y * s, r.width * s, r.height * s)

def run(p):
    c = p[0]; n = [int(float(v)) for v in p[1:]]
    if c == 'ping': return 'ok'
    if c in ('window', 'frame'): return show(n, c == 'frame')
    if c == 'minimize': last.iconify(); pump(500); return 'ok'
    if c == 'close':
        for w in wins.values(): w.hide()
        pump(200); return 'ok'
    if c == 'click': return click(*n)
    if c in ('keys', 'hold', 'modifiers') and not in_front(): return 'no another-window-is-in-front'
    if c == 'focus':
        last.deiconify(); last.present_with_time(Gdk.CURRENT_TIME); pump(300)
        x, y = last.get_position(); return click(x + 100, y + 100)
    if c == 'keys':
        got.clear()
        for i in range(n[0]): key(F8 + i % 2, True); pump(20); key(F8 + i % 2, False); pump(n[1] - 20)
        pump(400)   # a busy computer brings the last one late
        return 'ok %d' % len(got)
    if c == 'hold': key(F8, True); pump(n[0]); key(F8, False); return 'ok'   # the X server repeats it by itself
    if c == 'modifiers':
        for k in (SHIFT, CTRL): key(k, True); pump(40); key(k, False); pump(40)
        key(ALT, True); key(SHIFT, True); pump(40); key(SHIFT, False); key(ALT, False); return 'ok'
    if c == 'lamps':
        if A.outer: return 'no'
        l = [max([open(f).read().strip() for f in glob.glob('/sys/class/leds/input*::%s/brightness' % k)] or ['x']) for k in ('capslock', 'numlock', 'scrolllock')]
        if 'x' in l: return 'no'
        st = (ctypes.c_ubyte * 64)(); X.XkbGetState(D, 0x100, st)   # the locks: locked_mods
        return 'ok %s %d %d %d' % (' '.join(l), bool(st[11] & 2), bool(st[11] & 16), 0)
    return 'no'

done, end = '', time.monotonic() + A.minutes * 60
while time.monotonic() < end:
    pump(20)
    try: p = open(REQ).read().split()
    except OSError: continue
    if len(p) < 3 or p[-1] != 'end' or p[0] == done: continue
    done = p[0]
    if p[1] == 'quit': break
    try: a = run(p[1:-1])
    except Exception as e: a = 'no'; print('error', e, flush=True)
    print(' '.join(p), '->', a, flush=True)
    open(RES + '.tmp', 'w').write('%s %s end\n' % (done, a)); os.replace(RES + '.tmp', RES)
