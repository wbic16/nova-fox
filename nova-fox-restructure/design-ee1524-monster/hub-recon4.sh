#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo98
echo "===ATMOSPHERE all realms==="
sed -n '238,262p' "$T/world.js"
echo "===SURFACE BLOCK map==="
sed -n '3035,3050p' "$T/world.js"
echo "===HALYCON surface dressing==="
sed -n '3855,3880p' "$T/world.js"
sed -n '4065,4085p' "$T/world.js"
echo "===PACK lists _noteSeen / strike share==="
grep -n "_noteSeen\|PACK_SHARE\|strike share\|pack" "$T/world.js" | head -40
sed -n '2460,2485p' "$T/world.js"
sed -n '2225,2265p' "$T/world.js"
echo "===SNARE skip list==="
grep -n "snare" "$T/world.js" | head -40
echo "===PORTAL_ORDER game3==="
sed -n '10298,10312p' "$T/game3.js"
echo "===mesh head==="
sed -n '4636,4680p' "$T/game3.js"
echo "===test reach section tail (pattern for new section)==="
sed -n '7560,7650p' "$T/test3.mjs"
