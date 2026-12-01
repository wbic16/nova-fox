#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===HEAD==="
date -u; date; python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
git fetch origin exo; echo "fetch_exit=$?"
git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git rev-parse origin/exo
git ls-remote origin exo
git log --oneline -8
echo "tracked_dirty:"; git status --porcelain --untracked-files=no | wc -l; git status --porcelain | head -30
echo "builds:"; ls builds/ | grep -E '^demo[0-9]+$' | sort -V | tail -14
echo "demo96 exists?"; ls -ld builds/demo96 2>&1
echo "REBASE-NEEDED:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print "total",s}'
T=builds/demo95
echo "TREE=$T"; ls "$T" | head -50; wc -l "$T"/world.js "$T"/game3.js "$T"/test3.mjs "$T"/build3.py
grep -o "NF_SHIP_EE:[0-9]*" "$T/index.html" | sort | uniq -c
sha256sum "$T/index.html"
echo "===TABLES grep==="
grep -n "FIGHT_STAGE_TICKS\|FIGHT_STAGE_NAMES\|MONSTER_ACTIONS\|FIGHT_ACTION_BASE_TICKS\|MONSTER_ACCEL\|REALM_SURFACE_CAP\|MONSTER_STRIKE_ARC\|RECOIL_TICKS\|SNARE_TICKS\|SNARE_FACTOR\|PURSUIT_CAP\|FAMILIAR_RANGE\|PACK_SHARE\|DISENGAGE\|REENGAGE" "$T/world.js" | head -120
sed -n '380,570p' "$T/world.js"
echo "===REALMS==="
sed -n '80,130p' "$T/world.js"
grep -n "REALM_GEN" "$T/world.js" | head
sed -n '880,925p' "$T/world.js"
echo "===RISE HELPERS==="
grep -n "Rises\|riseKind\|thicket" "$T/world.js" | head -120
for n in huskRises flickerRises braceholdRises undercutRises stratumRises thicketRises; do echo "---$n---"; grep -n -A 12 "function $n\|const $n\|$n =" "$T/world.js" | head -30; done
echo "===CREATE SCROLL==="
sed -n '1295,1375p' "$T/world.js"
echo "===SPAWN==="
grep -n "function spawnMonster" "$T/world.js"
sed -n '2330,2420p' "$T/world.js"
echo "===COUNT / NOTESEEN / VISIBLE / CARRY==="
grep -n "_realmSurfaceCount\|_noteSeen\|function monsterVisible\|function carryMonster" "$T/world.js"
sed -n '2180,2250p' "$T/world.js"
sed -n '2360,2430p' "$T/world.js"
echo "===STRIKE SCAR SHARE==="
sed -n '2400,2510p' "$T/world.js"
echo "===FIGHT TICK==="
grep -n "_fightTick" "$T/world.js" | head
sed -n '2480,2580p' "$T/world.js"
echo "===HUNT SNARE PACK PACE ACCEL==="
grep -n "snare\|SNARE\|_noteSeen\|PACK\|pack\|Steps\|pace\|burst\|flickerClock\|guardTicks\|brace" "$T/world.js" | head -200
echo "===LOCAL RISE==="
sed -n '1900,1990p' "$T/world.js"
sed -n '3330,3450p' "$T/world.js"
echo "===GAME3==="
grep -n "MONSTER_INTROS\|introKindKey\|thicket" "$T/game3.js" | head -120
r=$(grep -n "MONSTER_INTROS" "$T/game3.js" | head -1 | cut -d: -f1); echo "intros at $r"; sed -n "$((r-2)),$((r+110))p" "$T/game3.js"
grep -n "PORTAL_ORDER" "$T/game3.js" | head; sed -n '10180,10210p' "$T/game3.js"
echo "===TEST3==="
grep -n "thicket\|Thicket\|THICKET" "$T/test3.mjs" | head -100
grep -n "from.*world\|import" "$T/test3.mjs" | head -20; sed -n '1,40p' "$T/test3.mjs"
echo "===GUMMY==="
grep -n "GUMMY_REALMS" "$T/world.js"
echo "===CLASSIFYSTROKE seam (demo95 change)==="
grep -n "classifyStroke\|firstDir" "$T/game3.js" | head -30
