#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
sed -n "$(grep -n '_monsterStep(m)' $A/world.js | head -1 | cut -d: -f1),+40p" $A/world.js
echo ===STRIKE===
sed -n "$(grep -n 'strikeMonster(m)' $A/world.js | head -1 | cut -d: -f1),+30p" $A/world.js
