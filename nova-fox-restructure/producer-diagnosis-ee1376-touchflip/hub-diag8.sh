#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== cdp 1080-1300 ==="
sed -n '1080,1300p' cdp_test3.mjs | grep -n "teleport\|pos.set\|realm\|Arrival\|memory\|check(" | head -80
echo "=== memory screen section ==="
L=$(grep -n "memory screen stands at Arrival" cdp_test3.mjs | cut -d: -f1); echo line=$L; sed -n "$((L-30)),$((L+10))p" cdp_test3.mjs
echo "=== rift opening on tune: game3 grep ==="
grep -n "openRift\|state.rift =\|beginTransit\|bridge.*tune\|149\|1,4,9\|\"149\"" game3.js | head -40
