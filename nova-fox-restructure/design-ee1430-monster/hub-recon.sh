#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===SECTION1 HEAD==="
date -u; date; python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git rev-parse origin/exo 2>/dev/null
git ls-remote origin exo
git log --oneline -5
echo "tracked_dirty_count:"; git status --porcelain --untracked-files=no | wc -l; git status --porcelain | head -20
echo "builds highest:"; ls builds/ | grep -E '^demo[0-9]*$' | sort -V | tail -5; ls -d builds/demo* 2>/dev/null | tail -5
echo "REBASE-NEEDED top md:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print "total",s}'
T=builds/demo82
[ -d "$T" ] || T=$(ls -d builds/demo* | sort -V | tail -1)
echo "TREE=$T"; ls "$T" | head -40; wc -l "$T"/world.js "$T"/game3.js "$T"/test3.mjs "$T"/build3.py 2>/dev/null
echo "===SECTION2 TABLES world.js==="
grep -n "FIGHT_STAGE_TICKS\|FIGHT_STAGE_NAMES\|MONSTER_ACTIONS\|FIGHT_ACTION_BASE_TICKS\|REALM_SURFACE_CAP\|MONSTER_STRIKE_ARC\|RECOIL_TICKS\|DISENGAGE_TICKS\|REENGAGE_TICKS\|SNARE_TICKS\|SNARE_FACTOR\|PURSUIT_CAP\|FAMILIAR_RANGE" "$T/world.js" | head -120
echo "--- tables context 400-520 ---"; sed -n '400,540p' "$T/world.js"
echo "===REALMS==="
grep -n "const REALMS\|REALM_GEN\|realmGravity\|mode:" "$T/world.js" | head -120
sed -n '80,180p' "$T/world.js"
echo "--- REALM_GEN context ---"; grep -n "REALM_GEN" "$T/world.js" | head; sed -n '740,830p' "$T/world.js"
echo "===SPAWN / RISE==="
grep -n "huskRises\|flickerRises\|braceholdRises\|Rises\|spawnMonster\|_createScroll\|_realmSurfaceCount\|guardian\|wisp" "$T/world.js" | head -200
echo "--- spawnMonster ---"; awk '/function spawnMonster|spawnMonster =|const spawnMonster/{p=NR} END{}' "$T/world.js"; grep -n "spawnMonster" "$T/world.js"
for r in $(grep -n "spawnMonster" "$T/world.js" | cut -d: -f1 | head -3); do echo ">> around $r"; sed -n "$((r-5)),$((r+80))p" "$T/world.js"; done
echo "===CREATE SCROLL RISE==="; sed -n '1150,1250p' "$T/world.js"
echo "===FIGHT TICK / STRIKE==="
grep -n "_fightTick\|strikeMonster\|guardTicks\|guardianStrikeDamage\|carryMonster\|monsterVisible" "$T/world.js" | head -80
for r in $(grep -n "function strikeMonster\|function carryMonster\|guardianStrikeDamage" "$T/world.js" | cut -d: -f1 | head -6); do echo ">> around $r"; sed -n "$((r-3)),$((r+90))p" "$T/world.js"; done
echo "--- fightTick ---"; r=$(grep -n "_fightTick" "$T/world.js" | head -1 | cut -d: -f1); sed -n "$((r-5)),$((r+140))p" "$T/world.js"
echo "===HUNT / SNARE / DISENGAGE==="
grep -n "snare\|SNARE\|disengage\|DISENGAGE\|REENGAGE\|flee\|gravity\|flipGravity" "$T/world.js" | head -160
sed -n '1540,1800p' "$T/world.js"
echo "===ACTIONS VERBS in fight==="
grep -n "'lunge'\|'spit'\|'guard'\|'brace'\|'roar'\|shadow-spit\|\"lunge\"\|\"spit\"" "$T/world.js" | head -120
echo "===DROPS/SCAR==="
grep -n "SCAR\|scar\|drop" "$T/world.js" | head -80
echo "===GAME3 MONSTER==="
grep -n "MONSTER_INTROS\|introKindKey\|buildMonsterMesh\|bracehold\|flicker\|husk\|guardian\|wisp\|glimmer\|surface" "$T/game3.js" | head -200
r=$(grep -n "MONSTER_INTROS" "$T/game3.js" | head -1 | cut -d: -f1); sed -n "$((r-5)),$((r+80))p" "$T/game3.js"
echo "===TEST3 pattern==="
grep -n "bracehold\|BRACEHOLD\|husk\|HUSK" "$T/test3.mjs" | head -120
echo "===BUILD3==="
grep -n "world.js\|game3.js\|test3\|demo" "$T/build3.py" 2>/dev/null | head -80; ls "$T"/*.py "$T"/*.mjs 2>/dev/null
echo "===PORTALS TERRAIN WATER SLOPE==="
grep -n "portal\|slope\|carve\|water\|terrace\|step:" "$T/world.js" | head -160
