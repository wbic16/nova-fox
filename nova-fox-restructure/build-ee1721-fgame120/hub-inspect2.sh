#!/bin/bash
set -u
D=~/nf-ship-ee1717/builds/demo164
echo "--- world groundHeightAt ---"
sed -n '2940,3010p' $D/world.js
echo "--- world tunnel ---"
sed -n '3820,3960p' $D/world.js
echo "--- world heightAt ---"
sed -n '1745,1770p' $D/world.js
echo "--- game imports of groundHeightAt / sub ---"
grep -n "groundHeightAt" $D/game3.js | head -n 40
grep -n "from.*world\|import.*world" $D/game3.js | head
sed -n '1,120p' $D/game3.js | grep -n "sub\|Subspace\|ground" | head -n 60
