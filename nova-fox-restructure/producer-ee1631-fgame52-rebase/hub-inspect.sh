#!/bin/bash
set +e
echo "=== INSPECT test3 conflict ==="
echo "--- merged lines 13440-13470 (conflict head) ---"
sed -n '13440,13470p' /tmp/ee1631/merged-test3.mjs
echo "--- merged lines 13840,13940 (conflict tail + after) ---"
sed -n '13840,13940p' /tmp/ee1631/merged-test3.mjs
echo "--- total merged lines: $(wc -l < /tmp/ee1631/merged-test3.mjs) current: $(wc -l < /tmp/ee1631/current-test3.mjs) other: $(wc -l < /tmp/ee1631/other-test3.mjs) base: $(wc -l < /tmp/ee1631/base-test3.mjs) ---"
echo "--- EOF block headers: current ---"
grep -n "PRESENCE FIX\|F-GAME-93 (EE 1610)\|F-GAME-94: HP bars\|F-GAME-95 (EE 1610)\|F-GAME-96 (EE 1613)\|F-GAME-97: threat presentation\|F-GAME-98\|portal-arrival\|Portal Integration\|arrival tells" /tmp/ee1631/current-test3.mjs | head -30
echo "--- EOF block headers: other ---"
grep -n "PRESENCE FIX\|F-GAME-93\|F-GAME-94\|portal-arrival\|Portal Integration\|arrival tells\|F-GAME-52" /tmp/ee1631/other-test3.mjs | head -30
echo "--- check counts ---"
for f in base other current merged; do echo "$f total_check=$(grep -c 'check(' /tmp/ee1631/$f-test3.mjs)"; done
echo "--- portal check names: other (the 17) ---"
grep -n 'check("' /tmp/ee1631/other-test3.mjs | sed -n '/13[0-9][0-9][0-9]/p' | head -5
awk 'NR>13000' /tmp/ee1631/other-test3.mjs | grep -n 'check("' | head -30
echo "--- last 15 lines of other ---"
tail -15 /tmp/ee1631/other-test3.mjs
echo "--- last 15 lines of current ---"
tail -15 /tmp/ee1631/current-test3.mjs
echo "--- last 15 lines of base ---"
tail -15 /tmp/ee1631/base-test3.mjs
echo "--- world/game3 delta exactness (clean merges) ---"
echo "world cur->merged changed=$(diff /tmp/ee1631/current-world.js /tmp/ee1631/merged-world.js | grep -c '^[<>]') base->other changed=$(diff /tmp/ee1631/base-world.js /tmp/ee1631/other-world.js | grep -c '^[<>]')"
echo "game3 cur->merged changed=$(diff /tmp/ee1631/current-game3.js /tmp/ee1631/merged-game3.js | grep -c '^[<>]') base->other changed=$(diff /tmp/ee1631/base-game3.js /tmp/ee1631/other-game3.js | grep -c '^[<>]')"
echo "world arrival markers merged: arrivalBeatId=$(grep -c 'arrivalBeatId' /tmp/ee1631/merged-world.js) arrivalLineFor=$(grep -c 'arrivalLineFor' /tmp/ee1631/merged-world.js) yawFacing=$(grep -c 'yawFacing' /tmp/ee1631/merged-world.js)"
echo "=== INSPECT DONE ==="
