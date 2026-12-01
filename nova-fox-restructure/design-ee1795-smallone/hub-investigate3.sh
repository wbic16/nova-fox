#!/bin/bash
set +e
cd /tmp/nf178 || { echo "run investigate1 first"; exit 1; }
echo "=== Prince ear-flick: _lastSoundAt writers/readers ==="
grep -n "_lastSoundAt" game3.js world.js test3.mjs
echo "--- syncPrince ---"
LN=$(grep -n "function syncPrince" game3.js | cut -d: -f1); echo "syncPrince_line=$LN"; sed -n "$((LN-10)),$((LN+90))p" game3.js
echo "=== PRINCE measures world.js (ear flick helpers) ==="
grep -n "PRINCE_" world.js | head -n 60
echo "=== fight action scheduling ==="
grep -n "FIGHT_STAGE_TICKS\|fightStage\|stageTicks\|actionAt\|nextAction\|fightClock\|FIGHT_" world.js | head -n 80
echo "=== fox action verbs / strike timing game3 ==="
grep -n "function strike\|playerStrike\|foxStrike\|doStrike\|beginFightAction\|fightAction" game3.js world.js | head -n 60
echo "=== stepFight / fight event resolution ==="
grep -n "stepFight" world.js game3.js | head -n 30
echo "=== prediction / anticipation / telegraph precedents ==="
grep -n -i "anticipat\|predict\|telegraph\|windup\|wind-up\|before.*lands\|leadMs\|LEAD_MS\|_MS =" world.js | head -n 80
grep -n -i "anticipat\|predict\|telegraph\|windup" game3.js | head -n 40
echo "=== timestamp Maps in game3 (voice gating idiom) ==="
grep -n "At = new Map\|At=new Map\|new Map()" game3.js | head -n 40
echo "=== flinch precedents: F-GAME-95 strike flinch ==="
grep -n -i "flinch" world.js game3.js test3.mjs | head -n 60
echo "=== END3 ==="
