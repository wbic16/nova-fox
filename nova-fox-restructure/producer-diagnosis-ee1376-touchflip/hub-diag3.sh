#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== grep touch crossing in cdp_test3.mjs ==="
grep -n "touch crossing\|touch flip\|ceiling landing\|touch tests cross\|flip button\|correction window\|second flip" cdp_test3.mjs
echo "=== grep in test3.mjs ==="
grep -n "correction\|flip" test3.mjs | head -80
echo "=== world/game grep shift/correction ==="
grep -n "correction\|known.*shift\|realmShift\|shift.*today\|spent" game3.js world.js *.js 2>/dev/null | head -120
