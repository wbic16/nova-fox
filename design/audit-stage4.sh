#!/bin/bash
# Stage 4: probe feasibility recon + demo19 unit run
set -u
cd ~/nf-repo || exit 1
echo "=== testclient README (repo copy) ==="
sed -n 1,60p engine/testclient/README.md 2>/dev/null || ls engine/testclient
echo "=== testclient client usage ==="
grep -n "argv\|URL\|url" engine/testclient/client.mjs | head -15
grep -n "argv\|URL\|url" engine/testclient/launch.mjs | head -15
echo "=== demo20: gravity console command ==="
grep -n "\"gravity\"" builds/demo20/game3.js | head -4
echo "=== demo20: board panel / shop ==="
grep -n -i "boardpanel\|board panel\|openboard" builds/demo20/game3.js | head -6
grep -n -i "function.*buy\|buyRung\|purchaseRung" builds/demo20/game3.js | head -6
grep -n -i "ladder" builds/demo20/game3.js | head -6
echo "=== demo20: form editor open trigger ==="
sed -n 3904,3935p builds/demo20/game3.js
echo "=== demo19 unit suite ==="
cd builds/demo19 && timeout 300 node test3.mjs 2>&1 | tail -4
