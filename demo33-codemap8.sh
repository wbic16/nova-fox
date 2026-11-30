#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== jump =="
grep -n 'jump\|Space' $A/game3.js | head -15
echo "== dragon =="
grep -rn 'dragon' $A/game3.js $A/world.js $A/economy.js | head -10
echo "== LADDER defs =="
grep -n 'LADDER\|rungById\|const RUNGS' $A/economy.js | head -10
echo "== sfx body =="
sed -n '130,300p' $A/game3.js
