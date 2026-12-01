#!/bin/bash
set -u
WT=~/nf-ship-ee1768; G=$WT/builds/demo174/game3.js; T=$WT/builds/demo174/test3.mjs
echo "=== syncPrince full ==="; grep -n "function syncPrince" $G
awk 'NR>=6400 && NR<=6600' $G | cat -n | sed 's/^/rel /'
echo "--- exact with abs lines syncPrince region ---"
sed -n '6430,6560p' $G | nl -ba -v6430
echo "=== world.js prince helpers ==="
grep -rn "princeEarFlick\|PRINCE_EAR_FLICK\|princeBranchSnapShouldFire\|princeMarkBranchSnap" $WT/builds/demo174/*.js $WT/builds/demo174/*.mjs 2>/dev/null | head -n 120
echo "=== sfx object start ==="; grep -n "const sfx\|sfx =\|class.*[Ss]fx\|strike(\|spit(\|princeBranchSnap" $G | head -n 200
