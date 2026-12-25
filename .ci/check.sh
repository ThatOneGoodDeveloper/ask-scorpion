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
