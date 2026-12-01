#!/bin/bash
# Item #5 TEST (rerouted) — hub recon: demo43 tree state, Jenkins state, load.
set -u
cd ~/nf-repo || { echo NO_NFREPO; exit 2; }
echo "=== HEAD / origin ==="
git rev-parse HEAD
git rev-parse origin/exo 2>/dev/null || echo "no origin/exo ref locally"
git merge-base --is-ancestor 621608cb234366bbedce02f5c37b3ef463700cfb HEAD && echo "621608c IS ancestor of HEAD" || echo "621608c NOT ancestor of HEAD"
echo "=== demo43 status (must be clean) ==="
git status --porcelain -- builds/demo43 | head -20
echo "(end demo43 status)"
echo "=== demo43 invariants ==="
sha256sum builds/demo43/index.html
grep -c 'NF_SHIP_EE:1081' builds/demo43/index.html || true
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo43/index.html | sort | uniq -c
node --check builds/demo43/cdp_test3.mjs && echo "node --check cdp_test3.mjs CLEAN"
wc -l builds/demo43/cdp_test3.mjs
echo "=== demo43 commit for cdp_test3.mjs ==="
git log --oneline -3 -- builds/demo43/cdp_test3.mjs
echo "=== hub load / chrome procs ==="
uptime
pgrep -c chrome 2>/dev/null || echo "0 chrome"
ss -ltnp 2>/dev/null | grep 9463 || echo "port 9463 free"
echo "=== Jenkins job state ==="
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n')
if [ -z "$TOKEN" ]; then TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n'); fi
echo "token_length=${#TOKEN}"
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e-demo27/api/json?tree=lastBuild[number,result,building],nextBuildNumber,inQueue,queueItem[*]" | head -c 1200; echo
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]" | head -c 600; echo
echo "=== unit quick state ==="
ls builds/demo43/test3.mjs builds/demo43/cdp_test3.mjs
