#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== subspace tick loop 1670-1760 (world.js) ==="
sed -n '1670,1760p' builds/demo96/world.js
echo "=== _guardianTick 2585-2680 ==="
sed -n '2585,2680p' builds/demo96/world.js
echo "=== inTheHall + DUNGEON guardianCell 340-360, 585-665 ==="
sed -n '340,360p' builds/demo96/world.js; sed -n '585,665p' builds/demo96/world.js
echo "=== spawnMonster init 2330-2375 ==="
sed -n '2330,2375p' builds/demo96/world.js
echo "=== game3 subspace tick caller 11940-11965 ==="
sed -n '11940,11965p' builds/demo96/game3.js
echo "=== TREE-TO-TREE WITHE delta: demo95@22f0e0a vs demo96@2534bfe ==="
mkdir -p /tmp/d1502-base /tmp/d1502-new
for f in world.js game3.js cdp_test3.mjs test3.mjs; do git show 22f0e0a:builds/demo95/$f > /tmp/d1502-base/$f 2>/dev/null; git show 2534bfe:builds/demo96/$f > /tmp/d1502-new/$f 2>/dev/null; echo "$f base=$(wc -c < /tmp/d1502-base/$f) new=$(wc -c < /tmp/d1502-new/$f) diff_lines=$(diff /tmp/d1502-base/$f /tmp/d1502-new/$f | wc -l)"; done
echo "--- cdp_test3.mjs tree diff (expect 0) ---"; diff /tmp/d1502-base/cdp_test3.mjs /tmp/d1502-new/cdp_test3.mjs | head -20
echo "--- world.js hunk headers ---"; diff -u /tmp/d1502-base/world.js /tmp/d1502-new/world.js | grep -E "^@@" | head -40
echo "--- game3.js hunk headers ---"; diff -u /tmp/d1502-base/game3.js /tmp/d1502-new/game3.js | grep -E "^@@" | head -40
echo "--- world diff touches monsterVisible/foxVision/guardian/phase-tick? ---"
diff -u /tmp/d1502-base/world.js /tmp/d1502-new/world.js | grep -iE "^[+-].*(monsterVisible|foxVision|guardian|inTheHall)" | head -20; echo "(only withe-table lines expected if any)"
diff -u /tmp/d1502-base/world.js /tmp/d1502-new/world.js | grep -c "^+.*withe"
echo "--- files differing demo95->demo96 (names, via diff of git ls-tree) ---"
diff <(git ls-tree -r --name-only 22f0e0a builds/demo95 | sed 's|demo95|demoX|') <(git ls-tree -r --name-only 2534bfe builds/demo96 | sed 's|demo96|demoX|') | head -20
for f in $(cd /tmp/d1502-base && ls); do :; done
# content diff for main sources only
for f in world.js game3.js cdp_test3.mjs test3.mjs build3.py page3.html; do git show 22f0e0a:builds/demo95/$f > /tmp/d1502-base/x 2>/dev/null; git show 2534bfe:builds/demo96/$f > /tmp/d1502-new/x 2>/dev/null; if ! cmp -s /tmp/d1502-base/x /tmp/d1502-new/x; then echo "DIFFERS: $f"; else echo "same: $f"; fi; done
