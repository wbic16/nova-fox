#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo95
echo "===JENKINS nova-fox-e2e lastBuild read-only==="
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; else echo "token_loaded_len=${#TOKEN}"; fi
BASE=http://100.88.154.1:8080
curl -s --max-time 20 -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=lastBuild[number,result,building,timestamp,duration],lastSuccessfulBuild[number],lastFailedBuild[number],nextBuildNumber" | python3 -m json.tool
echo "---lastBuild direct---"
curl -s --max-time 20 -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json?tree=number,result,building" | python3 -m json.tool
echo "===MONSTER_VISIBLE full==="
grep -n "monsterVisible" "$T/world.js" | head
sed -n '2385,2430p' "$T/world.js"
echo "===HUNT TICK pace/snare/accel branches==="
sed -n '1700,2000p' "$T/world.js"
echo "===FLICKER burst-stop clock==="
grep -n "flicker\|burst\|stopTicks\|_flicker" "$T/world.js" | head -80
echo "===BRACE frontal / guard glance==="
grep -n "frontal\|rear\|guardTicks\|brace" "$T/world.js" | head -80
sed -n '2430,2500p' "$T/world.js"
echo "===SPIT RANGES==="
grep -n "spit\|range\|RANGE" "$T/world.js" | grep -i "spit\|11\|9\|12" | head -60
echo "===ACCEL / pace factors full==="
sed -n '385,400p' "$T/world.js"
grep -n "0\.5\|paceFactor\|snaredSteps\|huskSteps\|braceholdSteps" "$T/world.js" | head -60
echo "===GAME3 thicket mesh/intro==="
grep -n "thicket" "$T/game3.js" | head -80
echo "===TEST thicket section lines==="
grep -n "thicket" "$T/test3.mjs" | head -120
echo "===ALL kind strings in world.js (audit)==="
grep -o '"[a-z-]*"' "$T/world.js" | sort | uniq -c | sort -rn | head -60
echo "===ENGAGE/DISENGAGE kind lists==="
grep -n "surface.*husk\|husk.*flicker\|kind ===\|kind !==" "$T/world.js" | head -100
