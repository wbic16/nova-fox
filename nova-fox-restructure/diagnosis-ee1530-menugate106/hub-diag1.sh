#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== RECON EE1530 ==="
date -Is; python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
git fetch origin exo 2>&1 | head -3; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"; echo "origin=$(git rev-parse origin/exo)"; git ls-remote origin exo | head -1
echo "branch=$(git rev-parse --abbrev-ref HEAD)"; echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -10
echo "--- REBASE-NEEDED top-level md ---"; TOT=0; for f in *.md; do c=$(grep -c "REBASE-NEEDED" "$f"); echo "$f $c"; TOT=$((TOT+c)); done; echo "REBASE_TOTAL=$TOT"
echo "--- demo99/demo100 ---"; ls -d builds/demo99 builds/demo100 2>&1
sha256sum builds/demo99/index.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" builds/demo99/index.html | head -1
echo "--- hub-japi.sh locate ---"; ls -l ~/hub-japi.sh /usr/local/bin/hub-japi.sh 2>&1; find ~ -maxdepth 3 -name "hub-japi.sh" 2>/dev/null | head -3
grep -h "8080\|BASE" $(find ~ -maxdepth 3 -name "hub-japi.sh" 2>/dev/null | head -1) 2>/dev/null | head -5
echo "--- Jenkins 105/106 fetch (token never printed) ---"
TOKEN=$(sudo -n sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt 2>/dev/null | head -1)
[ -z "$TOKEN" ] && TOKEN=$(sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt 2>/dev/null | head -1)
echo "token_len=${#TOKEN}"
BASE=http://100.88.154.1:8080
for BN in 105 106; do
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/consoleText" > /tmp/diag1530-$BN.txt
  echo "build $BN lines=$(wc -l < /tmp/diag1530-$BN.txt) bytes=$(wc -c < /tmp/diag1530-$BN.txt) md5=$(md5sum /tmp/diag1530-$BN.txt|cut -d' ' -f1)"
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print(' api',d.get('number'),d.get('result'),d.get('duration')); [print(' PARAM',p.get('name'),p.get('value')) for a in d.get('actions',[]) for p in (a.get('parameters') or [])]"
done
ls -l /tmp/e2e105-console.txt /tmp/e2e106-console.txt /tmp/e2e-pale-console.txt 2>&1
md5sum /tmp/e2e106-console.txt /tmp/diag1530-106.txt 2>&1
echo "=== DONE ==="
