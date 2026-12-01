#!/bin/bash
diff -U1 ~/nf-repo/builds/demo43/game3.js ~/nf-repo/builds/demo44/game3.js | awk '/^@@/{h=$0} /tunnelCoord|geoCoord|formCoord|genCoord|fightCoord|skillCoord/{print h; print}' | head -20
echo "--- demo44 BACKEND block:"
grep -n "Coord:" ~/nf-repo/builds/demo44/game3.js | head -12
echo "--- demo43 BACKEND block:"
grep -n "Coord:" ~/nf-repo/builds/demo43/game3.js | head -12
echo "--- P-2 game3 delta size before line 1173 (demo45->demo46 hunks):"
diff ~/nf-repo/builds/demo45/game3.js ~/nf-repo/builds/demo46/game3.js | grep -E "^[0-9]" | head
