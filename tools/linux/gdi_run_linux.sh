#!/bin/bash
# Runs the demo's autotest on the Ubuntu VM's desktop with the helper (tools/linux/gdi_helper.py). From the laptop:
#   bash tools/linux/sync.sh && bash $GM_LINUX source/GMDesktopInput_gml/GMDesktopInput.yyp GMDesktopInput
#   ssh <linux machine> 'bash ~/Github/GMDesktopInput/tools/linux/gdi_run_linux.sh'
export DISPLAY=${DISPLAY:-:0} XAUTHORITY=${XAUTHORITY:-/run/user/$(id -u)/gdm/Xauthority} XDG_RUNTIME_DIR=/run/user/$(id -u) DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$(id -u)/bus
D="$(cd "$(dirname "$0")" && pwd)"; S=~/.config/GMDesktopInput
rm -f $S/gmdesktopinput_autotest*
GDK_BACKEND=x11 python3 "$D/gdi_helper.py" --minutes 8 > /tmp/gdi_helper.log 2>&1 </dev/null & H=$!
lxrun GMDesktopInput GMDESKTOPINPUT_AUTOTEST=1
kill $H 2>/dev/null; echo "== helper"; cat /tmp/gdi_helper.log
echo "== with a made-up touchpad"   # fingers; its file is readable only for this run and goes away with it
sudo -n python3 "$D/touchpad.py" 0666 14 & sleep 2
lxrun GMDesktopInput GMDESKTOPINPUT_AUTOTEST=1 GMDESKTOPINPUT_PAD=1
wait
