#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "--- fall context game3 demo108 around 5886 ---"
grep -n "hurtPlayer(2" builds/demo108/game3.js
sed -n '5820,5900p' builds/demo108/game3.js
echo "--- monster damage callers context ---"
sed -n '6195,6210p' builds/demo108/game3.js; sed -n '6225,6305p' builds/demo108/game3.js
echo "--- diff 107 vs 108 hurtPlayer/monster/fall identical? ---"
diff builds/demo107/game3.js builds/demo108/game3.js | grep -i "hurt\|hp\|damage\|monsterAction\|vel" ; echo "grep_exit=$?"
echo "--- teleportTo steep: harness terrain steep pos in 115? console preceding slope ---"
grep -n "slope" /tmp/c115.txt | head
