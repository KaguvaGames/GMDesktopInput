#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMDesktopInput.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMDesktopInput/source/GMDesktopInput_gml/extensions/GMDesktopInput
ssh macmini "cd ~/Github && tar cf - GMDesktopInput/docs GMDesktopInput/source/GMDesktopInput_gml/scripts/GMDesktopInput_API GMDesktopInput/source/GMDesktopInput_gml/scripts/ExtensionCore_api \
  $E/GMDesktopInput.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json \
  \$(ls -d $E/libGMDesktopInput.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
