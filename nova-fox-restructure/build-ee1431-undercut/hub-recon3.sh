#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
echo "=== game3 bracehold refs ==="; grep -n "bracehold" game3.js | head -60
echo "=== MONSTER_INTROS ==="; sed -n '4640,4680p' game3.js
echo "=== buildMonsterMesh sig ==="; grep -n "buildMonsterMesh\|function monsterHurt\|function monsterMorph\|monsterHurt\|monsterMorph" game3.js | head -20
echo "=== test3 imports ==="; sed -n '1,60p' test3.mjs
echo "=== test3 bracehold section ==="; grep -n "bracehold" test3.mjs | head -40
echo "=== build3.py ==="; cat build3.py | head -80
