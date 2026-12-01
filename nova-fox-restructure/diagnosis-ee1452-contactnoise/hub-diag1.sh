#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== RECON ==="
date -Is; git rev-parse HEAD; git rev-parse origin/exo 2>/dev/null; git status --porcelain | head -50; echo "dirty_count=$(git status --porcelain | wc -l)"
ls -d builds/demo86 builds/demo88 builds/demo90 2>&1
sha256sum builds/demo90/game3.js builds/demo90/world.js builds/demo90/cdp_test3.mjs builds/demo88/game3.js builds/demo88/world.js builds/demo88/cdp_test3.mjs builds/demo86/game3.js builds/demo86/world.js builds/demo86/cdp_test3.mjs 2>&1
echo "=== CONSOLE 85 (/tmp/e2e1450-console.txt) ==="
wc -l /tmp/e2e1450-console.txt 2>&1
grep -n "feedback #24\|fight #24\|damage source\|monster contact\|contact noise\|sfx\|AudioContext\|ctx=" /tmp/e2e1450-console.txt 2>&1 | head -100
echo "--- console lines 95-135 ---"
sed -n '95,135p' /tmp/e2e1450-console.txt 2>&1
echo "--- console lines 1-60 ---"
sed -n '1,60p' /tmp/e2e1450-console.txt 2>&1
echo "=== HARNESS CHECK demo90 ==="
grep -n "landed hit sounds the contact noise" builds/demo90/cdp_test3.mjs builds/demo88/cdp_test3.mjs builds/demo86/cdp_test3.mjs
for f in builds/demo90/cdp_test3.mjs builds/demo88/cdp_test3.mjs builds/demo86/cdp_test3.mjs; do echo "--- $f context ---"; n=$(grep -n "landed hit sounds the contact noise" "$f" | head -1 | cut -d: -f1); echo "check_line=$n"; if [ -n "$n" ]; then s=$((n-70)); e=$((n+15)); sed -n "${s},${e}p" "$f" | cat -n | sed "s/^/rel:/"; fi; done
echo "=== GAME contactNoise / sfxStats demo90 ==="
grep -n "contactNoise\|contactNoises\|sfxStats\|checkMonsterContact\|stepFightEvents\|FIGHT_HEIGHT_TOLERANCE\|front.*hemisphere\|hemisphere" builds/demo90/game3.js | head -120
grep -n "contactNoise\|contactNoises" builds/demo90/world.js builds/demo88/game3.js builds/demo86/game3.js | head -120
echo "=== DIFF STATS 86->88, 88->90, 86->90 ==="
diff -q builds/demo86/game3.js builds/demo88/game3.js; diff -q builds/demo88/game3.js builds/demo90/game3.js; diff -q builds/demo86/cdp_test3.mjs builds/demo90/cdp_test3.mjs; diff -q builds/demo88/cdp_test3.mjs builds/demo90/cdp_test3.mjs
echo "--- diff 88->90 game3 hunks headers ---"
diff -u builds/demo88/game3.js builds/demo90/game3.js | grep -E "^@@|contactNoise|checkMonsterContact|stepFight|hurtPlayer|sfx" | head -200
echo "--- diff 88->90 world hunks headers ---"
diff -u builds/demo88/world.js builds/demo90/world.js | grep -E "^@@" | head -100
echo "--- diff 86->88 game3 contact-related ---"
diff -u builds/demo86/game3.js builds/demo88/game3.js | grep -E "^@@|contactNoise|checkMonsterContact|stepFight|hurtPlayer" | head -200
echo "=== JENKINS CONSOLES AVAILABLE ==="
ls -l /tmp/*e2e* /tmp/*console* 2>&1 | head -50
ls ~/.jenkins/jobs/nova-fox-e2e/builds/ 2>&1 | head; ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>&1 | head -20
find / -maxdepth 6 -path "*nova-fox-e2e/builds/82*" -o -maxdepth 6 -path "*nova-fox-e2e/builds/84*" 2>/dev/null | head -20
echo "=== DONE ==="
