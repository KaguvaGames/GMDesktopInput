#!/usr/bin/env python3
# A made-up touchpad in the Linux kernel (uinput), for gdi_run_linux.sh. Needs root: sudo python3 touchpad.py
# [mode of the device file, for example 0666] [how many times]. Two fingers move for 3 seconds each time, then the touchpad goes away.
import fcntl, glob, os, struct, sys, time
EV_SYN, EV_KEY, EV_ABS = 0, 1, 3
SLOT, MX, MY, TID, PRESSURE = 0x2f, 0x35, 0x36, 0x39, 0x3a
BTN_LEFT, FINGER, TOUCH, DOUBLE = 0x110, 0x145, 0x14a, 0x14d
f = os.open('/dev/uinput', os.O_WRONLY | os.O_NONBLOCK)
for b in (EV_SYN, EV_KEY, EV_ABS): fcntl.ioctl(f, 0x40045564, b)
for b in (BTN_LEFT, FINGER, TOUCH, DOUBLE): fcntl.ioctl(f, 0x40045565, b)
fcntl.ioctl(f, 0x4004556e, 0)   # INPUT_PROP_POINTER
amax = [0] * 64
amax[0], amax[1], amax[SLOT], amax[MX], amax[MY], amax[TID] = 1200, 700, 4, 1200, 700, 65535
for a in (0, 1, SLOT, MX, MY, TID): fcntl.ioctl(f, 0x40045567, a)
os.write(f, struct.pack('80sHHHHI', b'GDI made-up touchpad', 3, 0x1234, 0x5678, 1, 0) + struct.pack('64i', *amax) + struct.pack('192i', *([0] * 192)))
fcntl.ioctl(f, 0x5501)
time.sleep(0.8)
for n in glob.glob('/sys/class/input/event*/device/name'):
    if open(n).read().startswith('GDI made-up'):
        dev = '/dev/input/' + n.split('/')[4]
        if len(sys.argv) > 1: os.chmod(dev, int(sys.argv[1], 8))
        print(dev, flush=True)
def ev(t, c, v): os.write(f, struct.pack('llHHi', 0, 0, t, c, v))
time.sleep(1.5)
for again in range(int(sys.argv[2]) if len(sys.argv) > 2 else 1):
    for i in range(60):
        ev(EV_ABS, SLOT, 0)
        if i == 0: ev(EV_ABS, TID, 41); ev(EV_KEY, TOUCH, 1); ev(EV_KEY, FINGER, 1)
        ev(EV_ABS, MX, 300 + i * 5); ev(EV_ABS, MY, 350)
        if i >= 20:
            ev(EV_ABS, SLOT, 1)
            if i == 20: ev(EV_ABS, TID, 42)
            if i < 45: ev(EV_ABS, MX, 900); ev(EV_ABS, MY, 700 - i * 7)
            if i == 45: ev(EV_ABS, TID, -1)
        ev(EV_SYN, 0, 0); time.sleep(0.05)
    ev(EV_ABS, SLOT, 0); ev(EV_ABS, TID, -1); ev(EV_KEY, TOUCH, 0); ev(EV_SYN, 0, 0)
    time.sleep(0.3)
time.sleep(1)
fcntl.ioctl(f, 0x5502)
