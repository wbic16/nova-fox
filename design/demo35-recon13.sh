#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== tick rate / AGGRO_TICKS ====="
grep -n 'AGGRO_TICKS\s*=' $A/world.js
grep -n 'sub.tick(\|\.tick(player\|tickMonsters\|monsterTick' $A/game3.js $A/world.js | head -8
echo "===== NOVA_FOX3 handle ====="
sed -n '7920,7975p' $A/game3.js
echo "===== stepJoy ====="
grep -n 'function stepJoy\|joyMesh\|JOY' $A/game3.js | head -12
echo "===== sky/background ====="
grep -n 'scene.background\|scene.fog\|setSky\|skyColor' $A/game3.js | head -10
