#!/bin/bash
set +e
echo "=== INSPECT conflicts ==="
echo "--- game3 conflict region (merged lines 5780-5900) ---"
sed -n '5780,5900p' /tmp/ee1627/merged-game3.js | cat -n | sed 's/^/M+5779 /'
echo "--- game3: current region around flinch/stance ---"
grep -n "sfPose\|rotation.z\|stance97\|monsterThreatStance\|cuteMotion" /tmp/ee1627/current-game3.js | head -40
echo "--- game3: other region ---"
grep -n "sfPose\|rotation.z\|stance97\|monsterThreatStance\|cuteMotion" /tmp/ee1627/other-game3.js | head -40
echo "--- game3: base region ---"
grep -n "sfPose\|rotation.z\|stance97\|monsterThreatStance\|cuteMotion" /tmp/ee1627/base-game3.js | head -40
echo "--- test3 conflict region head/tail ---"
sed -n '13430,13480p' /tmp/ee1627/merged-test3.mjs
echo "... [conflict spans 13453-13852] ..."
sed -n '13600,13640p' /tmp/ee1627/merged-test3.mjs
echo "..."
sed -n '13830,13880p' /tmp/ee1627/merged-test3.mjs
echo "--- test3 markers current ---"
grep -n "F-GAME-97\|F-GAME-96\|F-GAME-95\|F-GAME-94\|F-GAME-93\|PRESENCE FIX" /tmp/ee1627/current-test3.mjs | head -40
echo "--- test3 markers other ---"
grep -n "F-GAME-97\|F-GAME-96\|F-GAME-95\|F-GAME-94\|F-GAME-93\|PRESENCE FIX" /tmp/ee1627/other-test3.mjs | head -40
echo "--- test3 markers base ---"
grep -n "F-GAME-97\|PRESENCE FIX" /tmp/ee1627/base-test3.mjs | head
echo "--- check counts ---"
for f in base other current; do echo "$f total_check=$(grep -c 'check(' /tmp/ee1627/$f-test3.mjs) f97_check=$(grep -c 'check(\"f97\|check(\"F-GAME-97' /tmp/ee1627/$f-test3.mjs)"; grep -o 'check("[a-z0-9-]*' /tmp/ee1627/$f-test3.mjs | sort | uniq -c | head -5; done
echo "--- world diff check: current->merged should equal base->other if clean ---"
echo "world cur->merged changed=$(diff /tmp/ee1627/current-world.js /tmp/ee1627/merged-world.js | grep -c '^[<>]') base->other changed=$(diff /tmp/ee1627/base-world.js /tmp/ee1627/other-world.js | grep -c '^[<>]')"
diff /tmp/ee1627/current-world.js /tmp/ee1627/merged-world.js | head -20
echo "=== INSPECT DONE ==="
