#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo96
echo "===demo97 absent?==="
ls -ld builds/demo97 2>&1
echo "===MR-ENTRY head==="
head -30 MR-ENTRY.md
echo "===ORCHID / HALYCON / PLAIN realm records==="
grep -n "orchid\|halycon\|plain" "$T/world.js" | head -80
echo "---REALMS block---"
sed -n '80,135p' "$T/world.js"
echo "---REALM_GEN block---"
grep -n "REALM_GEN" "$T/world.js" | head
sed -n '880,960p' "$T/world.js"
echo "===GUMMY_REALMS==="
grep -n "GUMMY" "$T/world.js" | head
echo "===PORTAL_ORDER game3==="
grep -n "PORTAL_ORDER" "$T/game3.js" | head
echo "===seed guard createScroll==="
grep -n "workshop\|blade-guide" "$T/world.js" | head -20
echo "===all FIGHT tables raw==="
sed -n '505,550p' "$T/world.js"
echo "===hp per kind spawnMonster==="
sed -n '2345,2380p' "$T/world.js"
echo "===visibility branches==="
grep -n "phase" "$T/world.js" | grep -i "kind\|visible\|husk\|bracehold\|flicker" | head -40
echo "===snare branches==="
grep -n "snare" "$T/world.js" | head -60
echo "===test3 withe section range==="
grep -n "withe:" "$T/test3.mjs" | head -5
grep -n "withe:" "$T/test3.mjs" | tail -5
grep -c "withe:" "$T/test3.mjs"
echo "===game3 withe lines==="
grep -n "withe" "$T/game3.js" | head -60
echo "===EE formula==="
python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1, 'unix', int(time.time()))"
