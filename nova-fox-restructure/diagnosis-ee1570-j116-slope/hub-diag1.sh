#!/bin/bash
set +e
echo "=== DIAG1 EE1570 #116 CONSOLE ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -4
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo109_index_sha=$(sha256sum builds/demo109/index.html 2>/dev/null)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo109/index.html | sort | uniq -c
echo "--- /tmp/e2e116-console.txt ---"
ls -l /tmp/e2e116-console.txt 2>&1
if [ -f /tmp/e2e116-console.txt ]; then
  echo "lines=$(wc -l < /tmp/e2e116-console.txt) bytes=$(wc -c < /tmp/e2e116-console.txt) sha=$(sha256sum /tmp/e2e116-console.txt)"
  grep -n "E2E-SUMMARY" /tmp/e2e116-console.txt
  echo "--- FAIL lines ---"
  grep -n "FAIL" /tmp/e2e116-console.txt
  echo "--- slope context -B12 -A16 ---"
  grep -n -B12 -A16 "slope probe" /tmp/e2e116-console.txt
  echo "--- foxSnap / foxSnapBefore grep ---"
  grep -n "foxSnap" /tmp/e2e116-console.txt
  echo "--- wentDown/went down grep ---"
  grep -n "wentDown\|went down" /tmp/e2e116-console.txt
  echo "--- narration grep ---"
  grep -n "narration is embedded" /tmp/e2e116-console.txt
  echo "--- neighbouring checks around slope (lines 230-275 raw) ---"
  sed -n '230,275p' /tmp/e2e116-console.txt
else
  echo "MISSING /tmp/e2e116-console.txt - fallback Jenkins REST"
  TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
  if [ -z "$TOKEN" ]; then TOKEN=$(sudo -n grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null); fi
  echo "TOKEN_LEN:${#TOKEN}"
  BASE="http://100.88.154.1:8080"
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/116/api/json" -o /tmp/j116-diag.json
  python3 -c "import json; d=json.load(open('/tmp/j116-diag.json')); print('build116 result',d.get('result'),'duration',d.get('duration'),'queueId',d.get('queueId')); [print(' params',[(p.get('name'),p.get('value')) for p in a.get('parameters',[])]) for a in d.get('actions',[]) if a and a.get('parameters')]" 2>&1
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/116/consoleText" -o /tmp/c116-diag.txt
  echo "fallback lines=$(wc -l < /tmp/c116-diag.txt) bytes=$(wc -c < /tmp/c116-diag.txt)"
  grep -n "E2E-SUMMARY\|FAIL\|foxSnap\|slope probe" /tmp/c116-diag.txt
  grep -n -B12 -A16 "slope probe" /tmp/c116-diag.txt
fi
echo "=== DIAG1 DONE ==="
