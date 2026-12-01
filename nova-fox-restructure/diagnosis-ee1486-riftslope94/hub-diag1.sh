#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== RECON ==="
date -Is; echo "HEAD=$(git rev-parse HEAD)"; echo "origin=$(git rev-parse origin/exo 2>/dev/null)"
git ls-remote origin exo 2>/dev/null | head -2
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -30
ls -d builds/demo93 builds/demo94 builds/demo95 2>&1
sha256sum builds/demo94/index.html builds/demo94/cdp_test3.mjs builds/demo94/game3.js builds/demo94/world.js builds/demo94/test3.mjs 2>&1
grep -o "NF_SHIP_EE:[0-9]*" builds/demo94/index.html | sort | uniq -c
echo "=== /tmp e2e94 saved console ==="
ls -l --time-style=full-iso /tmp/e2e94-console.txt /tmp/e2e-build-console.txt /tmp/e2e93-console.txt 2>&1
wc -l /tmp/e2e94-console.txt 2>&1; md5sum /tmp/e2e94-console.txt 2>&1
echo "=== FETCH JENKINS 93/94 consoleText via builders token (token never printed) ==="
TOKEN=$(sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt 2>/dev/null | head -1)
if [ -z "$TOKEN" ]; then TOKEN=$(sudo sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt 2>/dev/null | head -1); fi
echo "token_len=${#TOKEN}"
BASE=http://100.88.154.1:8080
for BN in 92 93 94; do
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/consoleText" > /tmp/diag1486-$BN.txt 2>/dev/null
  echo "build $BN lines=$(wc -l < /tmp/diag1486-$BN.txt) bytes=$(wc -c < /tmp/diag1486-$BN.txt)"
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print(' api',d.get('number'),d.get('result'),d.get('duration'))" 2>&1
done
echo "saved94_vs_fetched94:"; md5sum /tmp/e2e94-console.txt /tmp/diag1486-94.txt 2>&1; diff -q /tmp/e2e94-console.txt /tmp/diag1486-94.txt 2>&1
echo "=== DONE ==="
