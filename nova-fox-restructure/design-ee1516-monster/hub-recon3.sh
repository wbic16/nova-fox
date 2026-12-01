#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo97
echo "===510-560 world tables==="
sed -n '505,560p' "$T/world.js"
echo "===REALMS 86-123==="
sed -n '86,123p' "$T/world.js"
echo "===REALM_GEN all==="
sed -n '900,925p' "$T/world.js"
echo "===monsterVisible 2405,2445==="
sed -n '2405,2445p' "$T/world.js"
echo "===spawnMonster 2355,2385==="
sed -n '2355,2385p' "$T/world.js"
echo "===rise helpers defs==="
grep -n "export function.*Rises\|function.*Rises" "$T/world.js"
sed -n '3400,3520p' "$T/world.js"
echo "===fightTick spit range==="
sed -n '2495,2570p' "$T/world.js"
echo "===scar list==="
grep -n "scar\|Scar\|SCAR" "$T/world.js" | head -40
sed -n '2430,2500p' "$T/world.js"
echo "===pack / noteSeen defs==="
grep -n "_noteSeen\|strike-share\|share" "$T/world.js" | head -60
echo "===hunt pace snare 1860,1920==="
sed -n '1860,1925p' "$T/world.js"
echo "===game3 intros==="
grep -n "bloom" "$T/game3.js" | head -60
r=$(grep -n "MONSTER_INTROS" "$T/game3.js" | head -1 | cut -d: -f1); echo "intros $r"; sed -n "$((r)),$((r+60))p" "$T/game3.js"
echo "===game3 buildMonsterMesh bloom==="
grep -n "buildMonsterMesh" "$T/game3.js" | head
echo "===test bloom section head==="
grep -n "bloom:" "$T/test3.mjs" | head -20
grep -n "bloomRises\|halycon\|plain" "$T/test3.mjs" | head -40
sed -n '20,30p' "$T/test3.mjs"
echo "===jenkins try2==="
cat ~/hub-japi.sh | head -60
bash ~/hub-japi.sh GET "job/nova-fox-e2e/lastBuild/api/json" 2>&1 | head -c 3000; echo "japi_exit=$?"
