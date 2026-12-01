#!/bin/bash
set +e
echo "=== DIAG1 RECON + JENKINS START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f: $c"; TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "demo105_index_sha=$(sha256sum builds/demo105/index.html 2>/dev/null)"
echo "demo105_bytes=$(stat -c %s builds/demo105/index.html 2>/dev/null)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo105/index.html | sort | uniq -c
echo "--- demo trees on exo head ---"
ls builds/ | grep -E '^demo' | sort -V | tail -12
git ls-tree --name-only HEAD builds/ | tail -12
echo "--- branches ---"
git ls-remote origin | grep -E 'ee1555|ee1551' 
echo "--- jenkins ---"
TOKEN=$(grep '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo -n sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt 2>/dev/null | head -1); fi
echo "TOKEN_LEN:${#TOKEN}"
BASE="http://100.88.154.1:8080"
for n in 107 108 112 113; do
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/api/json" -o /tmp/j$n.json
  python3 -c "import json;d=json.load(open('/tmp/j$n.json'));print('build$n result',d.get('result'),'duration',d.get('duration'));print(' params',[(a.get('name'),a.get('value')) for a in (d.get('actions',[{}])[0].get('parameters',[]) if d.get('actions') else [])])" 2>&1
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/consoleText" -o /tmp/c$n.txt
  echo "console$n lines=$(wc -l < /tmp/c$n.txt) bytes=$(wc -c < /tmp/c$n.txt)"
  grep -n "E2E-SUMMARY" /tmp/c$n.txt
  echo "--- FAIL lines build $n ---"
  grep -n "FAIL" /tmp/c$n.txt
done
echo "=== #113 context around failures ==="
grep -n -B2 -A2 "narration is embedded" /tmp/c113.txt
grep -n -B4 -A4 "beyond subspace range" /tmp/c113.txt
grep -n -B6 -A6 "slope probe" /tmp/c113.txt
echo "=== check-name sets ==="
for n in 107 108 112 113; do grep -E "^(ok|FAIL)" /tmp/c$n.txt | sed -E 's/^[0-9TZ:.-]+ +//' | sed -E 's/^(ok|FAIL) +//' | sed 's/ *>.*//' | sort > /tmp/names$n.txt; echo "build$n names=$(wc -l < /tmp/names$n.txt)"; done
echo "diff names 107 vs 113:"; diff /tmp/names107.txt /tmp/names113.txt | head -40
echo "diff names 112 vs 113:"; diff /tmp/names112.txt /tmp/names113.txt | head -40
echo "=== DIAG1 DONE ==="
