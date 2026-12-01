#!/bin/bash
# Read-only recon pass 5: dial lock/SOS, deep stone take, jump physics, Joy's step/build, baseBlockAt body
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== A. dialIsUnlocked + dialLock ==="
grep -n "function dialIsUnlocked\|function dialLock\|dialIsUnlocked()" game3.js gdial.js | head -20
echo "--- dialLock body ---"
awk '/function dialLock/,/^}/' game3.js | head -60
echo "=== B. SOS target resolution ==="
grep -n "SOS_PATTERN\|\"SOS\"\|'SOS'" game3.js gdial.js world.js | head -25
echo "=== C. deepStone take / hatGranted (game3.js) ==="
grep -n "deepStone\|hatGranted\|Deep Stone" game3.js | head -30
echo "=== D. jump / step-up physics (game3.js) ==="
grep -n "JUMP\|jumpVel\|jump\b\|stepUp\|STEP_UP" game3.js | head -30
echo "=== E. buildJoy + stepJoy (game3.js 5070,5195) ==="
sed -n '5070,5195p' game3.js
echo "=== F. baseBlockAt body (world.js 3405,3445) ==="
sed -n '3405,3445p' world.js
