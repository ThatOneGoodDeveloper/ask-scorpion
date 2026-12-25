#!/bin/sh
# Builds "Ask Scorpion.app" with its engine inside, signed ad hoc, and zips it into out/.
set -eu
mkdir -p report out /tmp/work
run() { # name command...: keep the output in the report; show its end if it fails
  name="$1"; shift
  if ! "$@" > "report/$name.log" 2>&1; then tail -60 "report/$name.log"; exit 1; fi
  tail -5 "report/$name.log"
}
run app env FREEFALL_CONFIG=release FREEFALL_SIGNING=adhoc FREEFALL_LOCAL_SIGN=0 app/scripts/bundle.sh
APP=app/build/Freefall.app
strip -S "$APP/Contents/MacOS/Freefall"
cp LICENSE "$APP/Contents/Resources/LICENSE.txt"
run engine python3 scripts/dmg_brain.py stage --app "$APP" --cache /tmp/work/cache
run sign python3 scripts/dmg_brain.py sign --app "$APP" --identity "" --work /tmp/work
rm -rf "out/Ask Scorpion.app"
ditto "$APP" "out/Ask Scorpion.app"
codesign --verify --deep --strict "out/Ask Scorpion.app"
(cd out && ditto -c -k --keepParent "Ask Scorpion.app" Ask-Scorpion-mac-apple-chip.zip)
ls -la out
