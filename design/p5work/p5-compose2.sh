#!/bin/bash
A=~/nf-env/areas/p5realms/engine/integration
echo "--- P4 world.js hunks (demo43->demo44):"
diff ~/nf-repo/builds/demo43/world.js ~/nf-repo/builds/demo44/world.js | grep -E "^[0-9]" 
echo "--- P4 world.js: what is at its appended section (tail context):"
grep -n "tier\|Tier\|TIER" ~/nf-repo/builds/demo44/world.js | head -5
echo "--- P5 realmgen section anchor in p5realms world.js:"
grep -n "REALMGEN\|realmgen —\|Realm generation record\|the world record" $A/world.js | head -8
grep -n "^// ---" $A/world.js | sed -n '1,40p' | grep -B2 -A2 "189[0-9]\|19[0-9][0-9]" | head
echo "--- P5 game3.js hunks (demo46->p5realms):"
diff ~/nf-repo/builds/demo46/game3.js $A/game3.js | grep -E "^[0-9]"
echo "--- P3 game3.js hunks (demo46->p3):"
diff ~/nf-repo/builds/demo46/game3.js ~/nf-env/areas/p3/engine/integration/game3.js | grep -E "^[0-9]"
echo "--- demo44 total lines vs demo46 vs p5realms world.js:"
wc -l ~/nf-repo/builds/demo44/world.js ~/nf-repo/builds/demo46/world.js $A/world.js
