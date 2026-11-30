#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== RESERVED_BIND_CODES ====="
sed -n "$(grep -n 'RESERVED_BIND_CODES' $A/game3.js | head -1 | cut -d: -f1),+22p" $A/game3.js
echo "===== run key / shift ====="
grep -n 'Shift\|const run\|run =' $A/game3.js | head -8
echo "===== state hp ====="
grep -n 'maxHp\|hp:' $A/game3.js | head -6
echo "===== sfx kit ====="
grep -n 'strikeHit\|strikeKill\|battleIn\|chime\|hurt()' $A/game3.js | head -8
grep -n 'const sfx\|sfx = {' $A/game3.js | head -3
