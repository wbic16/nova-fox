#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== makeMonsterMesh head ====="
grep -n 'function makeMonsterMesh\|function buildAtlas\|function makeAtlas\|atlasCanvas' $A/game3.js | head -6
echo "===== syncMonsterMeshes ====="
sed -n "$(grep -n 'function syncMonsterMeshes' $A/game3.js | cut -d: -f1),+55p" $A/game3.js
echo "===== motes ====="
grep -n 'mote' $A/game3.js | head -12
echo "===== joyMesh creation ====="
sed -n '2744,2770p' $A/game3.js
