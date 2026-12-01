#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== demo22 vs demo20 full diff ==="
diff -rq builds/demo20 builds/demo22 && echo "IDENTICAL TREES"
echo "--- processes touching demo22? ---"
ps aux | grep -i 'demo22\|cp -a\|cp -r' | grep -v grep || echo "none"
echo "--- newest files in demo22 by mtime ---"
find builds/demo22 -type f -printf '%T@ %p\n' | sort -rn | head -n 3
find builds/demo22 -type f -printf '%T@ %p\n' | sort -n | head -n 3
date +%s

echo ""
echo "=== demo21 game3: ALL door lines ==="
grep -n 'door' builds/demo21/game3.js | head -n 60
echo "=== demo21 world.js door/idea lines ==="
grep -n 'door\|idea' builds/demo21/world.js | head -n 20
echo "=== demo20 world.js vs demo21 world.js ==="
diff -q builds/demo20/world.js builds/demo21/world.js
echo "=== demo21 test3.mjs idea line numbers ==="
grep -n 'idea' builds/demo21/test3.mjs | head -n 40
echo "=== demo21 test3 imports of ideas ==="
grep -n 'ideas' builds/demo21/test3.mjs | head
grep -n 'ideas\|forms' builds/demo20/test3.mjs | head

echo ""
echo "=== demo20 cdp round-B feature check ==="
grep -n 'walkThroughRift = \|walkThroughRift(ms\|async function walkThroughRift' builds/demo20/cdp_test3.mjs builds/demo21/cdp_test3.mjs
grep -n 'triVerts\|tTriVerts\|exitPointerLock' builds/demo20/cdp_test3.mjs | head
grep -n 'setDeviceMetricsOverride' builds/demo20/cdp_test3.mjs
sed -n '205,215p' builds/demo20/cdp_test3.mjs
grep -n 'formWorld().frame' builds/demo20/cdp_test3.mjs | head
grep -n 'worldPoint' builds/demo20/cdp_test3.mjs | head -n 3 || echo "no worldPoint in demo20"
echo "=== DONE ==="
