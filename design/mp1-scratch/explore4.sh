#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== monster mesh builder ==="; grep -n "monsterMeshes\|function.*[Mm]onsterMesh\|buildMonster" $D/game3.js | head -12
echo "=== NOVA_FOX3 handle ==="; sed -n '9795,9835p' $D/game3.js
echo "=== handle tail ==="; sed -n '9990,10018p' $D/game3.js
echo "=== animate loop ==="; sed -n '8696,8740p' $D/game3.js
echo "=== syncMonsterMeshes call site ==="; grep -n "syncMonsterMeshes" $D/game3.js
echo "=== text sprites? ==="; grep -n "CanvasTexture\|THREE.Sprite" $D/game3.js | head -8
