#!/bin/bash
set +e
cd /tmp/nf178 || { echo "run investigate1 first"; exit 1; }
echo "=== fox strike path game3: callers of strikeMonster ==="
grep -n "strikeMonster" game3.js | head -n 20
sed -n '8280,8330p' game3.js
echo "--- second caller ---"
sed -n '8400,8450p' game3.js
echo "=== strikeTarget + any windup/cooldown/animation delay ==="
sed -n '8383,8400p' game3.js
grep -n "ATTACK_ANIM\|swingAt\|strikeAt\|_strikePending\|pendingStrike\|cooldown\|CD_MS" game3.js | head -n 40
echo "=== world tick duration ==="
grep -n "650\|TICK_MS\|tickMs\|setInterval" world.js game3.js | grep -i "tick\|interval" | head -n 30
echo "=== _fightTick action scheduling (monster actions known ahead) ==="
sed -n '3430,3470p' world.js
grep -n "monsterActionInterval" world.js | head -3
LN=$(grep -n "export function monsterActionInterval" world.js | cut -d: -f1); sed -n "$((LN)),$((LN+14))p" world.js
echo "=== spawnMonster role chain ==="
sed -n '3260,3310p' world.js
echo "=== buildMonsterMesh branch starts + group scales ==="
grep -n "kind === \"\|kind==\"" game3.js | sed -n '1,10p'
awk 'NR>=5146 && NR<=6260 && (/if \(kind ===/ || /else if \(kind ===/ || /g.scale.setScalar/ || /userData\.(princeEars|longears|ears)/)' game3.js | head -n 60
grep -n "princeEars\|longearsEars\|userData.ears\|Ears =" game3.js | head -n 30
echo "=== ear mesh construction (mesa + pillar branches) ==="
grep -n "\"ear\"\|'ear'\|earL\|earR\|Ear\b" game3.js | head -n 40
echo "=== wal -> shared log scroll flush ==="
sed -n '2760,2800p' game3.js
grep -n "wal" game3.js | head -n 30
echo "=== the collect book ==="
sed -n '3295,3345p' game3.js
grep -n "collectBook\|COLLECT\|kill" game3.js | head -n 40
echo "=== world.js book of realms (6051 area) ==="
sed -n '6025,6075p' world.js
echo "=== daily log op 5893 ==="
sed -n '5880,5900p' world.js
echo "=== END5 ==="
