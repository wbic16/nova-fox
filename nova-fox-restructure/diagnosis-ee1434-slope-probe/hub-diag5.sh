#!/bin/bash
set +e
cd ~/nf-repo/builds/demo85 || exit 1
echo "=== DIAG5 ==="
echo "--- harness realm guards before legs (1865,1885 / 1935,1955 / 1988,2002) ---"
sed -n '1865,1885p' cdp_test3.mjs
sed -n '1935,1955p' cdp_test3.mjs
sed -n '1988,2002p' cdp_test3.mjs
echo "--- spawnMonster call sites world.js ---"
grep -n "spawnMonster(" world.js
echo "--- all undercut string sites world.js ---"
grep -n "undercut" world.js | head -60
echo "--- all undercut sites game3.js ---"
grep -n "undercut" game3.js
echo "--- #79 summary + slope ---"
grep -n "slope probe crosses\|E2E-SUMMARY" /tmp/e2e79-console.txt
echo "--- #80 monster lines ---"
grep -n -i "monster" /tmp/nf1432-console.txt | head -20
echo "DIAG5_DONE"
