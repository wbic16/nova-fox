#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo93
echo "===JENKINS nova-fox-e2e lastBuild read-only==="
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; else echo "token_loaded_len=${#TOKEN}"; fi
BASE=http://100.88.154.1:8080
curl -s --max-time 20 -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=lastBuild[number,result,building,timestamp,duration],lastSuccessfulBuild[number],lastFailedBuild[number],nextBuildNumber" | python3 -m json.tool
echo "---lastBuild direct---"
curl -s --max-time 20 -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json?tree=number,result,building" | python3 -m json.tool
echo "===MONSTER_VISIBLE full==="
grep -n "monsterVisible" "$T/world.js" | head
sed -n '2385,2420p' "$T/world.js"
echo "===CARRY exclusion==="
sed -n '2365,2390p' "$T/world.js"
echo "===NOTESEEN==="
sed -n '2206,2240p' "$T/world.js"
echo "===STRIKE SHARE list==="
sed -n '2440,2480p' "$T/world.js"
echo "===FIGHT TICK range==="
sed -n '2481,2545p' "$T/world.js"
echo "===GAME3 INTROS==="
grep -n "MONSTER_INTROS\|introKindKey" "$T/game3.js" | head
r=$(grep -n "MONSTER_INTROS" "$T/game3.js" | head -1 | cut -d: -f1); sed -n "$((r-2)),$((r+100))p" "$T/game3.js"
echo "===GAME3 stratum mesh==="
grep -n "stratum" "$T/game3.js" | head -60
echo "===TEST stratum section==="
grep -n "stratum" "$T/test3.mjs" | head -100
echo "===LOCAL RISE kind list==="
sed -n '1925,1980p' "$T/world.js"
echo "===CREATE guard workshop==="
sed -n '1300,1335p' "$T/world.js"
