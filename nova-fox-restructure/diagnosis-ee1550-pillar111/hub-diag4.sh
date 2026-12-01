#!/bin/bash
set +e
cd ~/nf-repo/builds/demo102 || exit 1
echo "=== world.js _guardianTick 2615-2760 ==="
sed -n '2615,2760p' world.js | awk -v s=2615 '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== world.js monsterVisible 2420-2510 ==="
sed -n '2420,2510p' world.js | awk -v s=2420 '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== world.js tick loop head 1730-1765 (phase rotation, interval caller) ==="
sed -n '1730,1765p' world.js | awk -v s=1730 '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== who calls tick / setInterval in game3.js + world.js ==="
grep -n "setInterval" world.js game3.js index.html | head -20
grep -n "\.tick(\|sub\.tick\|tick()" game3.js | head -20
echo "=== game3.js familiarSeen + visionReveals ==="
grep -n "familiarSeen\|visionReveals" game3.js | head -20
sed -n '6930,6970p' game3.js | awk -v s=6930 '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== cdp harness evalJs / sleep / waitFor definitions ==="
grep -n "evalJs\|function sleep\|const sleep\|async function waitFor\|function check" cdp_test3.mjs | head -30
sed -n '1,140p' cdp_test3.mjs | awk '{printf "%d: %s\n", NR, $0}'
echo "=== DONE ==="
