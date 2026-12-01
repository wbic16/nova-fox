#!/bin/bash
set -u
echo "=== PREP as $(whoami) ==="
bash ~/w3-job-prep.sh 2>&1
echo "prep_exit=$?"
ls -l /tmp/w3-setup.json
echo "=== TRIGGER ==="
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-w3keys"
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result],nextBuildNumber"; echo
curl -s -D /tmp/w3-trigger-headers.txt -o /tmp/w3-trigger-body.txt -w "trigger_http=%{http_code}\n" -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/build"
echo "--- headers ---"; cat /tmp/w3-trigger-headers.txt
echo "--- body ---"; cat /tmp/w3-trigger-body.txt; echo
LOC=$(grep -i '^Location:' /tmp/w3-trigger-headers.txt | tr -d '\r' | awk '{print $2}')
echo "queue_location=$LOC"
echo "$LOC" > /tmp/w3-queue-loc.txt
for i in $(seq 1 12); do
  sleep 10
  if [ -n "$LOC" ]; then
    Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json")
    echo "queue poll $i: $(echo "$Q" | head -c 800)"; echo
    if echo "$Q" | grep -q '"executable"'; then
      BN=$(echo "$Q" | python3 -c 'import sys,json; print(json.load(sys.stdin)["executable"]["number"])' 2>/dev/null)
      echo "BUILD_NUM=$BN"; echo "$BN" > /tmp/w3-buildnum.txt; break
    fi
    echo "$Q" | grep -q '"cancelled":true' && { echo QUEUE_CANCELLED; break; }
  fi
done
cat /tmp/w3-buildnum.txt 2>/dev/null || echo "buildnum_pending"
