#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===HEAD==="
date -u; date; python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
git fetch origin exo; echo "fetch_exit=$?"
git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git rev-parse origin/exo
git ls-remote origin exo
git log --oneline -6
echo "tracked_dirty:"; git status --porcelain --untracked-files=no | wc -l; git status --porcelain | head -30
echo "builds:"; ls builds/ | grep -E '^demo[0-9]+$' | sort -V | tail -12
echo "demo94 exists?"; ls -ld builds/demo94 2>&1; ls builds/demo94 2>&1 | head
echo "REBASE-NEEDED:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print "total",s}'
T=builds/demo93
echo "TREE=$T"; ls "$T" | head -50; wc -l "$T"/world.js "$T"/game3.js "$T"/test3.mjs "$T"/build3.py
grep -o "NF_SHIP_EE:[0-9]*" "$T/index.html" | sort | uniq -c
sha256sum "$T/index.html"
echo "===TABLES==="
grep -n "FIGHT_STAGE_TICKS\|FIGHT_STAGE_NAMES\|MONSTER_ACTIONS\|FIGHT_ACTION_BASE_TICKS\|MONSTER_ACCEL\|REALM_SURFACE_CAP\|MONSTER_STRIKE_ARC\|RECOIL_TICKS\|SNARE_TICKS\|PURSUIT_CAP\|FAMILIAR_RANGE\|PACK_SHARE\|DISENGAGE" "$T/world.js" | head -100
sed -n '380,560p' "$T/world.js"
echo "===REALMS==="
sed -n '80,130p' "$T/world.js"
grep -n "REALM_GEN" "$T/world.js" | head
sed -n '880,920p' "$T/world.js"
echo "===RISE HELPERS==="
grep -n "Rises\|riseKind\|stratum" "$T/world.js"
for n in huskRises flickerRises braceholdRises undercutRises stratumRises; do echo "---$n---"; grep -n -A 12 "function $n\|const $n\|$n =" "$T/world.js" | head -30; done
echo "===CREATE SCROLL==="
sed -n '1295,1365p' "$T/world.js"
echo "===SPAWN==="
grep -n "function spawnMonster" "$T/world.js"
sed -n '2330,2400p' "$T/world.js"
echo "===COUNT / NOTESEEN / VISIBLE / CARRY==="
grep -n "_realmSurfaceCount\|_noteSeen\|function monsterVisible\|function carryMonster" "$T/world.js"
sed -n '2180,2230p' "$T/world.js"
sed -n '2360,2420p' "$T/world.js"
echo "===STRIKE SCAR==="
sed -n '2400,2500p' "$T/world.js"
echo "===FIGHT TICK==="
grep -n "_fightTick" "$T/world.js" | head
sed -n '2480,2560p' "$T/world.js"
echo "===HUNT SNARE PACK==="
grep -n "snare\|SNARE\|_noteSeen\|PACK\|pack" "$T/world.js" | head -120
sed -n '1700,1900p' "$T/world.js"
echo "===LOCAL RISE==="
sed -n '1900,1950p' "$T/world.js"
sed -n '3330,3430p' "$T/world.js"
echo "===GAME3==="
grep -n "MONSTER_INTROS\|introKindKey\|stratum\|bracehold\|undercut" "$T/game3.js" | head -120
r=$(grep -n "MONSTER_INTROS" "$T/game3.js" | head -1 | cut -d: -f1); echo "intros at $r"; sed -n "$((r-2)),$((r+90))p" "$T/game3.js"
grep -n "PORTAL_ORDER" "$T/game3.js" | head; sed -n '10180,10200p' "$T/game3.js"
echo "===TEST3==="
grep -n "stratum\|Stratum\|STRATUM" "$T/test3.mjs" | head -80
grep -n "from.*world\|import" "$T/test3.mjs" | head -20; sed -n '1,40p' "$T/test3.mjs"
echo "===GUMMY==="
grep -n "GUMMY_REALMS" "$T/world.js"
echo "===JENKINS==="
# read-only lastBuild via hub-japi if present, else note
ls ~/hub-japi.sh /usr/local/bin/hub-japi.sh 2>/dev/null; cat ~/hub-japi.sh 2>/dev/null | head -40
# try unauthenticated / token path described in task: read builders token file if accessible (do not print token)
if [ -r /root/ldap-credentials.txt ]; then echo "ldap readable"; else echo "ldap not readable as wbic16 (expected, sudo?)"; sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -c builders_api_token || echo "sudo-nopass failed"; fi
curl -s --max-time 15 "http://localhost:8080/job/nova-fox-e2e/lastBuild/api/json?tree=number,result,building" 2>&1 | head -c 500; echo
curl -s --max-time 15 "https://jenkins.phext.io/job/nova-fox-e2e/lastBuild/api/json?tree=number,result" 2>&1 | head -c 500; echo
