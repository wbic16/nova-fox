#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== contactNoise fn demo90 (470-510) ==="; sed -n '470,510p' builds/demo90/game3.js
echo "=== contactNoise fn demo88 ==="; sed -n '470,510p' builds/demo88/game3.js
echo "=== checkMonsterContact demo90 (5981-6070) ==="; sed -n '5981,6075p' builds/demo90/game3.js
echo "=== checkMonsterContact demo88 (approx 5830-5950) ==="; grep -n "function checkMonsterContact" builds/demo88/game3.js; s=$(grep -n "function checkMonsterContact" builds/demo88/game3.js | cut -d: -f1); e=$((s+95)); sed -n "${s},${e}p" builds/demo88/game3.js
echo "=== stepFightEvents demo90 (5905-5980) ==="; sed -n '5905,5980p' builds/demo90/game3.js
echo "=== stepFightEvents demo88 ==="; s=$(grep -n "function stepFightEvents" builds/demo88/game3.js | cut -d: -f1); e=$((s+75)); sed -n "${s},${e}p" builds/demo88/game3.js
echo "=== hurtPlayer demo90 ==="; s=$(grep -n "function hurtPlayer" builds/demo90/game3.js | head -1 | cut -d: -f1); echo "line=$s"; e=$((s+60)); sed -n "${s},${e}p" builds/demo90/game3.js
echo "=== hurtPlayer demo88 ==="; s=$(grep -n "function hurtPlayer" builds/demo88/game3.js | head -1 | cut -d: -f1); echo "line=$s"; e=$((s+60)); sed -n "${s},${e}p" builds/demo88/game3.js
echo "=== DIFF checkMonsterContact region 88->90 ==="
diff -u builds/demo88/game3.js builds/demo90/game3.js | sed -n '/checkMonsterContact/,+5p' | head
# full diff hunks around fight/contact: print diff with context filtered by hunk ranges near those functions - dump full diff to file stats
diff -u builds/demo88/game3.js builds/demo90/game3.js > /tmp/diff8890-game3.txt; wc -l /tmp/diff8890-game3.txt
grep -n "^@@" /tmp/diff8890-game3.txt
echo "=== Jenkins 82/84 consoles via API (read-only) ==="
ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>&1 | tail -20
for b in 82 84 85; do echo "--- build $b log fight lines ---"; grep -n "fight #24\|contact noise\|monster contact drops\|landed hit sounds" /var/lib/jenkins/jobs/nova-fox-e2e/builds/$b/log 2>&1 | head -20; done
ls -l /tmp/e2e1438-console.txt; grep -n "fight #24\|landed hit\|monster contact" /tmp/e2e1438-console.txt
echo "=== F-GAME-44 commits in phantom worktree ==="
git -C ~/nf-phantom log --oneline -8 2>&1; git -C ~/nf-phantom show --stat ed06e20 2>&1 | head -30; git -C ~/nf-phantom show --stat 22dff5d 2>&1 | head -30
echo "=== DONE ==="
