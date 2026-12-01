#!/bin/bash
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== spawn rest ==="; sed -n '1730,1780p' world.js
echo "=== MONSTER_ACTIONS ==="; grep -n "MONSTER_ACTIONS\|monsterActionDamage\|monsterActionInterval" world.js | head
sed -n '330,420p' world.js
echo "=== game3 sync ==="; sed -n '4661,4820p' game3.js
echo "=== game3 slam ==="; grep -n "slam" game3.js | head -n 30
