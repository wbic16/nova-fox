#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===HEAD==="
date -u; date; python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
git fetch origin exo; echo "fetch_exit=$?"
git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git rev-parse origin/exo
git ls-remote origin exo
git log --oneline -10
echo "tracked_dirty:"; git status --porcelain --untracked-files=no | wc -l; git status --porcelain | head -40
echo "builds:"; ls builds/ | grep -E '^demo[0-9]+$' | sort -V | tail -16
echo "demo97 exists?"; ls -ld builds/demo97 2>&1
echo "demo98 exists?"; ls -ld builds/demo98 2>&1; ls builds/demo98 2>&1 | head
echo "REBASE-NEEDED:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print "total",s}'
ls *.md
T=builds/demo97
echo "TREE=$T"; ls "$T" | head -60; wc -l "$T"/world.js "$T"/game3.js "$T"/test3.mjs "$T"/build3.py 2>&1
grep -o "NF_SHIP_EE:[0-9]*" "$T/index.html" | sort | uniq -c
sha256sum "$T/index.html"; ls -l "$T/index.html"
echo "===TABLES grep==="
grep -n "FIGHT_STAGE_TICKS\|FIGHT_STAGE_NAMES\|MONSTER_ACTIONS\|FIGHT_ACTION_BASE_TICKS\|MONSTER_ACCEL\|REALM_SURFACE_CAP" "$T/world.js" | head -60
sed -n '380,580p' "$T/world.js"
echo "===REALMS==="
sed -n '80,135p' "$T/world.js"
grep -n "REALM_GEN\|PORTAL_ORDER" "$T/world.js" "$T/game3.js" | head -40
sed -n '880,960p' "$T/world.js"
echo "===RISE HELPERS==="
grep -n "Rises\|riseKind\|bloom" "$T/world.js" | head -160
echo "===CREATE SCROLL riseKind==="
grep -n "_createScroll\|riseKind" "$T/world.js" | head -20
sed -n '1330,1380p' "$T/world.js"
echo "===SPAWN==="
grep -n "function spawnMonster\|spawnMonster" "$T/world.js" | head
sed -n '2330,2450p' "$T/world.js"
echo "===VISIBLE COUNT CARRY==="
grep -n "_realmSurfaceCount\|function monsterVisible\|_noteSeen" "$T/world.js" | head -40
sed -n '2195,2280p' "$T/world.js"
sed -n '2395,2510p' "$T/world.js"
echo "===FIGHT TICK spit range==="
grep -n "_fightTick" "$T/world.js" | head
sed -n '2480,2600p' "$T/world.js"
echo "===SNARE PACE==="
grep -n "SNARE_TICKS\|SNARE_FACTOR\|MONSTER_ACCEL" "$T/world.js" | head -30
sed -n '3330,3500p' "$T/world.js"
echo "===GAME3 intros==="
grep -n "MONSTER_INTROS\|introKindKey\|bloom" "$T/game3.js" | head -120
echo "===TEST3 bloom==="
grep -n "bloom\|Bloom\|BLOOM" "$T/test3.mjs" | head -120
grep -n "from.*world\|^import" "$T/test3.mjs" | head -20; sed -n '1,40p' "$T/test3.mjs"
echo "===GUMMY / PORTAL game3==="
grep -n "GUMMY_REALMS\|PORTAL_ORDER" "$T/world.js" "$T/game3.js" | head -20
for f in world.js game3.js; do echo "---$f portal---"; grep -n -A 12 "PORTAL_ORDER" "$T/$f" | head -40; done
