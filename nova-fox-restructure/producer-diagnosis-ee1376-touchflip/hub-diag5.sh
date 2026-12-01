#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== walkThroughRift def ==="
grep -n "walkThroughRift\|function.*Rift\|bridge" cdp_test3.mjs | head -60
awk '/walkThroughRift *=|const walkThroughRift|async function walkThroughRift/,/^  };/' cdp_test3.mjs | head -120
grep -n "walkThroughRift" cdp_test3.mjs
echo "=== context around first definition ==="
L=$(grep -n "walkThroughRift" cdp_test3.mjs | head -1 | cut -d: -f1); echo line=$L; sed -n "$((L-5)),$((L+80))p" cdp_test3.mjs
echo "=== tuning diff world.js hunks headers ==="
grep -E "^@@|^diff" /tmp/nf1376/tuning.diff | head -120
echo "=== tuning diff: grep context Arrival|rift|portal|door|placement|clear|guard|spawn ==="
grep -n "Arrival\|rift\|portal\|clearMonsters\|placeOk\|guard\|LOGIN\|spawn" /tmp/nf1376/tuning.diff | head -160
