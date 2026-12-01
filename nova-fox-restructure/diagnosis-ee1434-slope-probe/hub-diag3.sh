#!/bin/bash
set +e
cd ~/nf-repo/builds/demo85 || exit 1
echo "=== DIAG3 LINE CITATIONS demo85 ==="
echo "--- cdp_test3.mjs slope check ---"
grep -n "rift-slope\|slope probe crosses\|slopeOut" cdp_test3.mjs
echo "--- game3.js probe/rift symbols ---"
grep -n "nfLegSlope\|nfWalkProbe\|nfWalkFailLine\|function riftStep\|beginTransit\|NF_TRIGGER2\|RIFT_RANGE\|the two gates" game3.js | head -60
echo "--- game3.js nfWalkProbe..nfLegSlope excerpt ---"
awk 'NR>=11700 && NR<=11860' game3.js | cat -n | sed 's/^/REL /' 
echo "--- actual line numbers via sed markers ---"
grep -n "rift-slope" game3.js | head
echo "--- world.js deltaRiver / heightAt / carve ---"
grep -n "deltaRiver\|function heightAt\|heightAt" world.js | head -40
echo "--- world.js _createScroll realm/delta/undercut ---"
grep -n "_createScroll\|undercutRises\|delta" world.js | head -80
echo "--- riftStep excerpt ---"
grep -n "riftStep" game3.js | head
echo "DIAG3_DONE"
