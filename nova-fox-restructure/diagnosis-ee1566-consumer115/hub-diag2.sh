#!/bin/bash
set +e
echo "=== DIAG2 NARRATION + SLOPE + HUM DELTA ==="
cd ~/nf-repo || exit 1
echo "--- narration leg demo107 ---"
grep -n "narration is embedded" builds/demo107/cdp_test3.mjs
grep -n -A12 "narration is embedded" builds/demo107/cdp_test3.mjs | head -40
echo "--- narration leg demo108 ---"
grep -n "narration is embedded" builds/demo108/cdp_test3.mjs
grep -n -A12 "narration is embedded" builds/demo108/cdp_test3.mjs | head -40
echo "cdp_diff_107_108_lines:"; diff builds/demo107/cdp_test3.mjs builds/demo108/cdp_test3.mjs | wc -l; diff builds/demo107/cdp_test3.mjs builds/demo108/cdp_test3.mjs | head -20
echo "--- EXPECTED_BEATS demo107 build3.py ---"
grep -n "EXPECTED_BEATS" builds/demo107/build3.py; sed -n '80,115p' builds/demo107/build3.py
echo "--- EXPECTED_BEATS demo108 build3.py ---"
grep -n "EXPECTED_BEATS" builds/demo108/build3.py; sed -n '80,115p' builds/demo108/build3.py
echo "--- build3 diff 107 vs 108 ---"
diff builds/demo107/build3.py builds/demo108/build3.py
echo "--- MANIFEST rows ---"
grep -c "" audio/narration-audio-joy/MANIFEST.md; grep -n "BEAT-dance\|BEAT-wash\|BEAT-sandmelt" audio/narration-audio-joy/MANIFEST.md
ls -l audio/narration-audio-joy/beat-dance.mp3; sha256sum audio/narration-audio-joy/beat-dance.mp3
echo "--- embedded beat counts index ---"
for t in demo107 demo108; do echo "$t BEAT-dance=$(grep -o 'BEAT-dance' builds/$t/index.html | wc -l) BEAT-wash=$(grep -o 'BEAT-wash' builds/$t/index.html | wc -l)"; done
echo "--- slope leg demo107 ---"
grep -n "slope probe crosses\|slopeSnap\|foxSnap" builds/demo107/cdp_test3.mjs
grep -n -B3 -A20 "slope probe crosses" builds/demo107/cdp_test3.mjs | head -60
echo "--- slope leg demo108 ---"
grep -n "slope probe crosses\|slopeSnap\|foxSnap" builds/demo108/cdp_test3.mjs
grep -n -B3 -A20 "slope probe crosses" builds/demo108/cdp_test3.mjs | head -60
echo "--- game3 nfLegSlope / nfWalkFailLine demo108 ---"
grep -n "nfLegSlope\|nfWalkFailLine\|went down mid-probe" builds/demo108/game3.js | head -20
grep -n -A30 "function nfWalkFailLine" builds/demo108/game3.js | head -50
echo "--- slope/probe diff 107 vs 108 game3/world ---"
diff builds/demo107/game3.js builds/demo108/game3.js > /tmp/d108-game.diff; echo "game_diff_lines=$(wc -l < /tmp/d108-game.diff)"; cat /tmp/d108-game.diff
echo "--- world diff 107 vs 108 ---"
diff builds/demo107/world.js builds/demo108/world.js > /tmp/d108-world.diff; echo "world_diff_lines=$(wc -l < /tmp/d108-world.diff)"; cat /tmp/d108-world.diff
echo "--- test3 diff 107 vs 108 (stat) ---"
diff builds/demo107/test3.mjs builds/demo108/test3.mjs > /tmp/d108-test.diff; echo "test_diff_lines=$(wc -l < /tmp/d108-test.diff)"; head -120 /tmp/d108-test.diff
echo "--- files differing 107 vs 108 ---"
diff -rq builds/demo107 builds/demo108
echo "--- hurt / damage sources in game3 demo108 ---"
grep -n "hp -=\\|hp-=\\|health -=\\|hurtPlayer\\|state.hp\\|\\.hp =" builds/demo108/game3.js | head -60
echo "--- check name sets clean ---"
for n in 107 112 113 114 115; do
  sed -E 's/^\[[^]]+\][[:space:]]+//' /tmp/c$n.txt | grep -E '^[[:space:]]+(ok|FAIL)[[:space:]]+' | sed -E 's/^[[:space:]]+(ok|FAIL)[[:space:]]+//; s/[[:space:]]*>.*$//; s/[[:space:]]+$//' | sort -u > /tmp/clean$n.txt
  echo "build$n clean_names=$(wc -l < /tmp/clean$n.txt)"
done
echo "diff clean 114 vs 115:"; diff /tmp/clean114.txt /tmp/clean115.txt
echo "diff clean 107 vs 114:"; diff /tmp/clean107.txt /tmp/clean114.txt
echo "diff clean 113 vs 115:"; diff /tmp/clean113.txt /tmp/clean115.txt
echo "--- next free tree ---"
git ls-tree --name-only HEAD builds/ | grep -oE 'demo[0-9]+' | sort -t o -k3 -n | tail -5
for wt in $(git worktree list --porcelain | grep '^worktree ' | cut -d' ' -f2); do if [ -d "$wt/builds" ]; then echo "$wt: $(ls $wt/builds | grep -E '^demo1(09|10|11)' | tr '\n' ' ')"; ls "$wt/builds" | grep -E '^demo(109|110|111)$' | sed "s/^/FOUND_IN $wt /"; fi; done
echo "branches with demo109:"; git ls-remote origin | head -30
for b in $(git branch -a | sed 's/^[* ]*//'); do git ls-tree --name-only "$b" builds/demo109 2>/dev/null | sed "s/^/demo109 in $b: /"; done | head -20
echo "demo109_on_exo_head:"; git ls-tree HEAD builds/demo109; echo "demo109_dir_nf-repo:"; ls -d builds/demo109 2>&1
echo "=== DIAG2 DONE ==="
