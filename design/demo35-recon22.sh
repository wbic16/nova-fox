#!/bin/bash
A=/home/wbic16/nf-env/areas/demo35/engine/integration
S=$(grep -n 'function tryStrike' $A/game3.js | cut -d: -f1)
E=$(awk -v s=$S 'NR>s && /^}/ {print NR; exit}' $A/game3.js)
echo "tryStrike: $S..$E"
sed -n "${S},${E}p" $A/game3.js > /home/wbic16/trystrike-exact.txt
grep -n 'battleIn()' $A/game3.js | head -2
grep -n 'guardianStrikeDamage\|guardianPhase' $A/game3.js | head -3
grep -n 'import' $A/game3.js | head -6
