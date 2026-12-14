"""Writes the demo's .yy files and GMDesktopInput.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMDesktopInput_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_gdi_app')
write(os.path.join(d, 'obj_gdi_app.yy'), object_yy('obj_gdi_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_gdi_demo", "scr_gdi_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_gdi_demo', 'rm_gdi_demo.yy'), room_yy('rm_gdi_demo', ['obj_gdi_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMDesktopInput", "extensions/GMDesktopInput/GMDesktopInput.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMDesktopInput_API"] + SCRIPTS]
res += [("obj_gdi_app", "objects/obj_gdi_app/obj_gdi_app.yy"), ("rm_gdi_demo", "rooms/rm_gdi_demo/rm_gdi_demo.yy")]
write(os.path.join(G, 'GMDesktopInput.yyp'), project_yy('GMDesktopInput', res, ['rm_gdi_demo']))
print('ok', len(res), 'resources')
