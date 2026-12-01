#!/bin/bash
set +e
D=~/nf-build-ee1690/builds/demo159
echo "=== encounterState body (14620-14660 game3.js) ==="
sed -n '14620,14660p' $D/game3.js
echo "=== grep encounter in game3.js ==="
grep -n "encounter" $D/game3.js | head -60
echo "=== grep encounter in world.js ==="
grep -n "encounter" $D/world.js | head -40
echo "=== DIAG4 DONE ==="
