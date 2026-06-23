#!/bin/bash
# Capture all 23 slides. Chrome --headless=new writes the PNG but doesn't exit,
# so launch detached, wait for the file to finish writing, then kill it.
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
BASE="file:///Users/davidlu/Documents/Githubcoding/%E4%BC%81%E4%B8%9Aagent%E5%AE%8F%E8%A7%82deck/deck-shot.html"
mkdir -p /tmp/slides
rm -f /tmp/slides/s_*.png
for n in $(seq 0 22); do
  nn=$(printf "%02d" "$n")
  out="/tmp/slides/s_$nn.png"
  rm -rf "/tmp/cs2-$n"
  "$CHROME" --headless=new --disable-gpu --no-sandbox --user-data-dir="/tmp/cs2-$n" \
    --hide-scrollbars --force-device-scale-factor=2 --window-size=1600,1000 \
    --virtual-time-budget=3500 --screenshot="$out" "$BASE?n=$n" >/dev/null 2>&1 &
  pid=$!
  for i in $(seq 1 30); do
    sleep 0.5
    if [ -s "$out" ]; then
      s1=$(stat -f%z "$out" 2>/dev/null); sleep 0.4; s2=$(stat -f%z "$out" 2>/dev/null)
      if [ "$s1" = "$s2" ] && [ "${s1:-0}" -gt 5000 ]; then break; fi
    fi
  done
  kill -9 "$pid" 2>/dev/null; wait "$pid" 2>/dev/null
  echo "n=$n -> $([ -s "$out" ] && stat -f%z "$out" || echo MISSING) bytes"
done
echo "=== captured: $(ls /tmp/slides/s_*.png 2>/dev/null | wc -l) / 23 ==="