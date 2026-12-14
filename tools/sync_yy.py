"""Puts into GMDesktopInput.yy what extgen's output lacks (run by tools/mac/extgen.sh; twice does no harm): the description,
the HTML5 file and the iOS framework. No permission and no text for the stores: on phones the extension only says NotSupported."""
import json, pathlib, re, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[1]
F = ROOT / 'source/GMDesktopInput_gml/extensions/GMDesktopInput/GMDesktopInput.yy'
d = json.loads(re.sub(r',(\s*[}\]])', r'\1', F.read_text(encoding='utf-8')))


def framework(n):
    return {"$GMExtensionFrameworkEntry": "", "%Name": n, "embed": 0, "name": n, "resourceType": "GMExtensionFrameworkEntry", "resourceVersion": "2.0",
            "weakReference": False}


d['description'] = 'Unusual inputs of a computer: MacBook lid angle, trackpad pressure and fingers, typing rhythm, the windows of the desktop, lock lights'
d['androidPermissions'] = []
d['androidcodeinjection'] = ''
d['iosSystemFrameworkEntries'] = [framework('Foundation.framework')]
d['iosThirdPartyFrameworkEntries'] = [framework('GMDesktopInput.xcframework')]
d['options'] = []
d['ioscodeinjection'] = ''
F.write_text(json.dumps(d, indent=2, ensure_ascii=False) + '\n', encoding='utf-8', newline='\n')
subprocess.check_call([sys.executable, str(ROOT / 'tools/web/make_web.py')])
print('GMDesktopInput.yy:', len(d['files'][0]['functions']), 'functions')
