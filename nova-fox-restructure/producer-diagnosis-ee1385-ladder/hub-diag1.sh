#!/bin/bash
set +e
echo "=== DIAG1 EE1385 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "local_head=$(git rev-parse HEAD)"
echo "lsremote=$(git ls-remote origin exo)"
git fetch origin exo 2>&1 | head -5; echo "origin_exo=$(git rev-parse origin/exo)"
echo "--- tmp consoles ---"; ls -la /tmp/e2e*.txt /tmp/*console* 2>/dev/null | head -20
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "TOKEN_LEN:${#TOKEN}"
mkdir -p /tmp/nf1385
for bn in 59 62 64 65 66; do
  curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$bn/consoleText" > /tmp/nf1385/console-$bn.txt 2>/dev/null
  curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$bn/api/json" > /tmp/nf1385/api-$bn.json 2>/dev/null
  echo "build $bn lines=$(wc -l < /tmp/nf1385/console-$bn.txt) summary=$(grep -E 'E2E-SUMMARY' /tmp/nf1385/console-$bn.txt | tail -1)"
  python3 -c "import json; d=json.load(open('/tmp/nf1385/api-$bn.json')); print('  params/result:', d.get('result'), [(a.get('parameters')) for a in d.get('actions',[]) if a.get('parameters')])" 2>&1 | head -3
done
echo "=== DIAG1 DONE ==="
