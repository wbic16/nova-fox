#!/bin/bash
set -u
echo "=== HOST/TIME ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime
echo "=== ITEM6 WORKTREE ==="
cd /home/wbic16/nf-item6 || { echo NF_ITEM6_MISSING; exit 0; }
echo "HEAD=$(git rev-parse HEAD)"; git status --porcelain=v1 -b | head -20
git log --oneline -3
cd builds/demo67 || exit 0
sha256sum index.html _built_module3.mjs; stat -c '%s %n' index.html
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
grep -n "933\|934\|935\|936\|94[0-9][0-9]\|PORT\|port" cdp_test3.mjs | head -20
echo "=== UNIT ==="
timeout 600 node test3.mjs > /tmp/demo67-unit-ee1203.log 2>&1; echo "UNIT_EXIT=$?"
tail -5 /tmp/demo67-unit-ee1203.log; grep -c "husk:" /tmp/demo67-unit-ee1203.log || true
echo "=== EXO ==="
cd /home/wbic16/nf-repo && git fetch origin exo 2>&1; echo "fetch_exit=$? origin_exo=$(git rev-parse origin/exo)"
echo "=== JENKINS JOB CONFIG ==="
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("nextBuild",d.get("nextBuildNumber")); lb=d.get("lastBuild") or {}; print("lastBuild",lb.get("number"),lb.get("result")); [print("prop",p) for p in d.get("property") or []]' 2>&1 | head -60
echo "--- job config.xml (grep) ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/config.xml" | grep -E "TREE|PORT|BRANCH|branch|nf-|demo|command|hudson.tasks.Shell" -A2 -B2 | head -120
echo "=== QUEUE ==="
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("items", len(d.get("items") or []))'
echo "=== DONE ==="
