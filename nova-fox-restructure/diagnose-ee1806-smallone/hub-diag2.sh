#!/bin/bash
set +e
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) load=$(cat /proc/loadavg)"
D178=~/nf-ship-ee1792/builds/demo178; D179=~/nf-build-ee1797/builds/demo179; D180=~/nf-consumer-ee1805/builds/demo180
echo "--- contactNoise function game3 179 ---"
grep -n "contactNoise\|contactNoises" "$D179/game3.js" | head -60
grep -n "contactNoise\|contactNoises" "$D179/world.js" | head -60
echo "--- extract contactNoise def ---"
LN=$(grep -n "contactNoise()" "$D179/game3.js" | head -1 | cut -d: -f1); echo "LN=$LN"; sed -n "$((LN-5)),$((LN+25))p" "$D179/game3.js"
echo "--- diff 178 vs 179 around contactNoise ---"
diff -u "$D178/game3.js" "$D179/game3.js" | grep -n "contactNoise" ; echo "game3_contactNoise_diff_lines_above (empty=unchanged)"
diff -u "$D178/world.js" "$D179/world.js" | grep -n "contactNoise\|contact" ; echo "world_contact_diff_above"
echo "--- waitFor implementation in cdp ---"
grep -n "waitFor" "$D180/cdp_test3.mjs" | head -5
sed -n '1,120p' "$D180/cdp_test3.mjs" | grep -n -A 20 "waitFor"
awk '/async function waitFor|function waitFor|const waitFor/{found=NR} found && NR>=found && NR<=found+25' "$D180/cdp_test3.mjs"
echo "--- history of this flake in code comments ---"
grep -n "Jenkins #54\|Jenkins #36\|noises 0" "$D180/cdp_test3.mjs"
echo "--- dwell/contact invocation site ---"
grep -n "sfx.contactNoise\|contactNoise" "$D179/game3.js" "$D179/world.js"
for f in game3.js world.js; do LN2=$(grep -n "contactNoise" "$D179/$f" | grep -v "stats\|sfxStats\|//" | head -5); echo "$f call sites: $LN2"; done
# show caller context in whichever file calls it
for file in "$D179/game3.js" "$D179/world.js"; do for ln in $(grep -n "\.contactNoise()" "$file" | cut -d: -f1); do echo "== $file:$ln =="; sed -n "$((ln-30)),$((ln+10))p" "$file"; done; done
echo "--- invuln / dwell gating near caller ---"
grep -n "invulnUntil" "$D179/game3.js" | head -20
echo "=== DIAG2 DONE ==="
