#!/bin/bash
set +e
cd ~/nf-repo || exit 1
D=builds/demo96
echo "=== failing check string in cdp_test3.mjs ==="
grep -n "out of phase, the Keeper is not seen\|fox vision" $D/cdp_test3.mjs | head -60
echo "=== check context in cdp (around first fox vision) ==="
N=$(grep -n "fox vision" $D/cdp_test3.mjs | head -1 | cut -d: -f1); echo "line=$N"
if [ -n "$N" ]; then S=$((N-120)); [ $S -lt 1 ] && S=1; E=$((N+120)); sed -n "${S},${E}p" $D/cdp_test3.mjs; fi
echo "=== game-side fox vision / phase / Keeper symbols ==="
grep -n "foxVision\|fox vision\|Keeper\|keeper\|outOfPhase\|out of phase\|phase" $D/game3.js | head -120
grep -n "foxVision\|Keeper\|keeper\|phase" $D/world.js | head -80
echo "=== exposed handles ==="
grep -n "vision\|phase" $D/game3.js | grep -i "NOVA_FOX3\|export\|window\." | head -40
