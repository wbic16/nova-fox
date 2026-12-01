#!/bin/bash
set +e
echo "=== DIAG5 DELTAS + PILLAR START ==="
cd ~/nf-repo || exit 1
echo "--- demo103->demo105 source diffs stat ---"
for f in game3.js world.js test3.mjs build3.py page3.html; do echo "$f diff_lines=$(diff builds/demo103/$f builds/demo105/$f 2>/dev/null | wc -l)"; done
echo "--- world.js diff 103 vs 105 ---"
diff builds/demo103/world.js builds/demo105/world.js | head -100
echo "--- game3.js diff hunks headers ---"
diff builds/demo103/game3.js builds/demo105/game3.js | grep -E "^[0-9]" | head -40
diff builds/demo103/game3.js builds/demo105/game3.js > /tmp/gamediff.txt; wc -l /tmp/gamediff.txt; head -300 /tmp/gamediff.txt
echo "--- PILLAR: demo103 already contains pillar? ---"
grep -c "pillar" builds/demo103/world.js builds/demo105/world.js builds/demo103/game3.js builds/demo105/game3.js
echo "--- demo106 existence ---"
ls -d builds/demo106 2>/dev/null || echo "demo106 absent in nf-repo"
git ls-tree --name-only origin/ee1555-hum-cue builds/ 2>/dev/null | tail -5
git rev-parse origin/ee1555-hum-cue 2>/dev/null
echo "=== DIAG5 DONE ==="
