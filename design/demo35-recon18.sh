#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== syncMonsterMeshes tail ====="
sed -n "$(($(grep -n 'function syncMonsterMeshes' $A/game3.js | cut -d: -f1)+55)),+50p" $A/game3.js
echo "===== updatePlayer ====="
sed -n "$(grep -n 'function updatePlayer' $A/game3.js | cut -d: -f1),+75p" $A/game3.js
