#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=$(ls -d builds/demo* | sort -V | tail -1); echo "TREE=$T"; cd "$T" || exit 9
echo "=== spawnMonster ==="; grep -n "function spawnMonster\|spawnMonster" world.js | head
r=$(grep -n "spawnMonster" world.js | head -1 | cut -d: -f1); sed -n "$((r-10)),$((r+110))p" world.js
echo "=== _realmSurfaceCount ==="; grep -n "_realmSurfaceCount" world.js | head; r=$(grep -n "function _realmSurfaceCount\|_realmSurfaceCount =" world.js | head -1 | cut -d: -f1); sed -n "$((r-2)),$((r+20))p" world.js
echo "=== strikeMonster ==="; r=$(grep -n "function strikeMonster" world.js | head -1 | cut -d: -f1); sed -n "$((r)),$((r+150))p" world.js
echo "=== rise helpers ==="; grep -n "Rises" world.js; sed -n '3050,3140p' world.js
echo "=== snare/hunt splits ==="; sed -n '1520,1740p' world.js
echo "=== disengage ==="; sed -n '1950,2010p' world.js
echo "=== guardianTick ==="; r=$(grep -n "_guardianTick\|guardianTick" world.js | head -1 | cut -d: -f1); sed -n "$((r-5)),$((r+120))p" world.js
echo "=== steps helpers ==="; grep -n "FLICKER_BURST\|FLICKER_STOP\|flickerCycle\|huskSteps\|braceholdSteps\|snaredSteps\|function.*Steps\|_flickerClock\|_braceAcc\|undercut" world.js | head -80; sed -n '3020,3070p' world.js
echo "=== role/pack ==="; grep -n "role.*stalker\|pack\|_noteSeen\|PACK_SHARE\|solitary" world.js | head -80
echo "=== game3 intros ==="; grep -n "MONSTER_INTROS" game3.js; r=$(grep -n "MONSTER_INTROS" game3.js | head -1 | cut -d: -f1); sed -n "$((r)),$((r+80))p" game3.js
echo "=== game3 wisp spawn & mesh ==="; sed -n '165,185p' game3.js; grep -n "buildMonsterMesh" game3.js | head
echo "=== delta river ==="; sed -n '825,880p' world.js; grep -n "river\|channel\|carve\|water\|WATER" world.js | head -60
echo "=== REALM_GEN full ==="; sed -n '755,785p' world.js
echo "=== build3.py ==="; sed -n '1,120p' build3.py
echo "=== test imports ==="; sed -n '1,50p' test3.mjs
echo "=== monsterVisible / carry ==="; r=$(grep -n "function monsterVisible\|monsterVisible" world.js | head -1 | cut -d: -f1); sed -n "$((r-5)),$((r+60))p" world.js; r=$(grep -n "function carryMonster\|carryMonster" world.js | head -1 | cut -d: -f1); sed -n "$((r-5)),$((r+40))p" world.js
echo "=== slope / height / terrain kinds ==="; grep -n "slope\|heightAt\|SLOPE" world.js | head -80
echo "=== all kind strings ==="; grep -oE '"(surface|husk|flicker|bracehold|undercut|guardian|wisp)"' world.js | sort | uniq -c; grep -oE '"(surface|husk|flicker|bracehold|undercut|guardian|wisp)"' game3.js | sort | uniq -c
