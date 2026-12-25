#!/bin/sh
# Starts what was just built on this Mac and takes pictures of it. Demo data only; nothing is clicked.
set -u
A="$PWD/out/Ask Scorpion.app"
BIN="$(cd app && swift build -c release --show-bin-path)"
mkdir -p report
{
  echo "engine: $("$A/Contents/Resources/brain/python/bin/python3" -I -B -m freefall --version 2>&1 | tail -3)"
  open "$A"; sleep 12
  if pgrep -f "Ask Scorpion.app/Contents/MacOS" >/dev/null; then echo "app: still running after 12 s"; else echo "app: NOT running"; fi
  pgrep -fl "Ask Scorpion.app" | cut -c1-200
  screencapture -x report/desktop.png && echo "desktop picture taken"
  pkill -f "Ask Scorpion.app" || true; sleep 2
  cp ~/Library/Logs/DiagnosticReports/Freefall* report/ 2>/dev/null && echo "THERE IS A CRASH REPORT" || echo "no crash report"
  cp ~/Library/Logs/Freefall/brain.log report/ 2>/dev/null || true
} 2>&1 | tee report/start.txt

# The same start as on a person's Mac after setup: does the engine run and answer?
{
  defaults write app.scorpion.assistant onboarded -bool true
  defaults write app.scorpion.assistant disclosureAccepted -bool true
  rm -rf ~/Library/Logs/Freefall
  open "$A"; sleep 30
  echo "--- processes"; pgrep -fl "Ask Scorpion.app" | cut -c1-220
  echo "--- listening ports"; lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null | grep -i -E "python|freefall" | cut -c1-200
  echo "--- send one instant command"
  "$BIN/freefall-client" connect --mode dry-run --text "scroll down" --once 15 2>&1 | tail -30
  echo "--- the app's permission report"; cat "$HOME/Library/Application Support/Freefall/readiness.json"
  echo; echo "--- engine log"; tail -60 ~/Library/Logs/Freefall/brain.log 2>&1 | cut -c1-250
  screencapture -x report/after-setup.png
  pkill -f "Ask Scorpion.app"; sleep 2
  echo "--- doctor"; "$A/Contents/Resources/brain/python/bin/python3" -I -B -m freefall doctor 2>&1 | tail -30
} > report/engine-run.txt 2>&1
cat report/engine-run.txt

shot() { # name theme
  rm -f /tmp/frame
  "$A/Contents/MacOS/Freefall" --shot "$1" --theme "$2" --frame-file /tmp/frame >/dev/null 2>&1 &
  pid=$!; sleep 3.5
  [ -f /tmp/frame ] && screencapture -x -o -l "$(cat /tmp/frame)" "report/$1-$2.png"
  kill $pid 2>/dev/null; wait $pid 2>/dev/null
}
for theme in light dark; do
  rm -f /tmp/frame
  "$BIN/freefall-client" overlay-demo --sheet --theme "$theme" --seconds 4 --frame-file /tmp/frame >/dev/null 2>&1 &
  pid=$!; sleep 2.5
  [ -f /tmp/frame ] && screencapture -x -o -l "$(cat /tmp/frame)" "report/scorpion-$theme.png"
  wait $pid 2>/dev/null
  for w in popover popover-demo onboarding settings; do shot "$w" "$theme"; done
done
ls report
grep -q "app: still running" report/start.txt
