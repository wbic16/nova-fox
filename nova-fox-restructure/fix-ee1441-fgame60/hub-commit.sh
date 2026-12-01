#!/bin/bash
cd ~/nf-ee1427 || exit 1
echo "=== diff demo86 vs demo88 (names) ==="
diff -rq builds/demo86 builds/demo88 || true
echo "=== diffstat vs demo86 ==="
for f in world.js game3.js test3.mjs; do echo "--- $f"; diff builds/demo86/$f builds/demo88/$f | grep -c "^[<>]"; done
echo "=== NF_SHIP_EE stamp token in demo88/game3.js (NF_SHIP_EE:<digits> occurrences) ==="
grep -o "NF_SHIP_EE:[0-9]*" builds/demo88/game3.js | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo86/game3.js | sort | uniq -c
echo "=== shaping-strike Hall refusal untouched (diff game3 hunks headers) ==="
diff builds/demo86/game3.js builds/demo88/game3.js | head -n 60
echo "=== git status ==="
git status --short | head -n 20
git add builds/demo88 || exit 1
git status --short | head -n 20
git -c user.name="Penelope Emberi Mirrorborn" -c user.email="penelope@phext.io" commit -m "demo88: F-GAME-60 the softlock — shaft foothold spiral runs hall floor to surface (world.js dungeonBlockAt); rifts ground at the fox's standing level in the Hall (game3.js openRift/riftEnd feetY seam); 6 pins in test3.mjs (1509/0)" || exit 1
git log --oneline -2
git rev-parse HEAD
