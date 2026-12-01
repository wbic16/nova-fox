#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo114 || exit 1
echo "=== world computeScore ==="
sed -n '4320,4400p' world.js
echo "=== coinFloater + scoreline updater ==="
sed -n '9090,9250p' game3.js
echo "=== who calls that updater ==="
grep -n 'refreshScoreline\|updateScoreline\|9209\|scoreline' game3.js
# find function name containing 9209
awk 'NR>=9000 && NR<=9220' game3.js | grep -n 'function'
echo "=== sub definition ==="
grep -n 'const sub\|let sub\|sub =\|subscribe\|onWal\|wal.*callback\|addListener' game3.js | head -n 120
