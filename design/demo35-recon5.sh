#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== DEEPSTONE in game3 ====="
grep -n 'DEEPSTONE\|deepStone' $A/game3.js | head -25
echo "===== BLOCK def in world.js ====="
grep -n 'DEEPSTONE' $A/world.js | head
echo "===== block textures ====="
grep -n 'DEEPSTONE\|deepstone' $A/game3.js $A/world.js | grep -i 'textur\|color\|0x' | head
echo "===== item meshes (pieces?) ====="
grep -n 'syncItemMeshes\|itemMesh\|ITEM_DEFS' $A/game3.js | head -12
grep -n 'heart' $A/game3.js | head -20
