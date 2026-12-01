#!/bin/bash
set -u
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; date -Is; uptime
echo "=== hub-japi.sh ==="; cat /home/wbic16/hub-japi.sh 2>/dev/null | sed 's/TOKEN=.*/TOKEN=<redacted>/; s/-u "builders:[^"]*"/-u builders:<redacted>/' | head -20
echo "=== ls-remote exo ==="; cd /home/wbic16/nf-repo && git ls-remote origin exo 2>&1
git fetch origin exo 2>&1; echo "nf-repo origin/exo=$(git rev-parse origin/exo) HEAD=$(git rev-parse HEAD)"; git log --oneline -6 origin/exo
echo "=== nf-consumer42 ==="; cd /home/wbic16/nf-consumer42 && git fetch origin exo 2>&1; echo "c42 origin/exo=$(git rev-parse origin/exo) HEAD=$(git rev-parse HEAD)"; git log --oneline -6 HEAD; git log --oneline -4 origin/exo; echo "--- c42 status ---"; git status --porcelain=v1 -b | head -20
echo "--- c42 demo55 hashes ---"; sha256sum builds/demo55/index.html builds/demo55/lite.html 2>/dev/null; stat -c '%s %n' builds/demo55/index.html builds/demo55/lite.html 2>/dev/null; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo55/index.html | sort | uniq -c; grep -c tunnelServesLink builds/demo55/world.js builds/demo55/game3.js; ls builds/demo55/gdial.js 2>/dev/null && echo "gdial present in c42 demo55"
echo "--- demo55@origin/exo hashes ---"; cd /home/wbic16/nf-repo; git show origin/exo:builds/demo55/index.html 2>/dev/null | sha256sum; git show origin/exo:builds/demo55/index.html 2>/dev/null | wc -c; git show origin/exo:builds/demo55/world.js 2>/dev/null | grep -c tunnelServesLink; git ls-tree --name-only origin/exo builds/demo55/ 2>/dev/null | grep -E 'gdial|lite' ; echo "(end ls-tree grep)"
echo "=== Jenkins nova-fox-e2e recent builds ==="
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=builds[number,result,building,duration]{0,8},lastBuild[number,result,building]"; echo
for n in 25 26; do echo "--- build $n ---"; curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/api/json?tree=number,result,building,duration,actions[parameters[name,value]]"; echo; done
echo "=== Item5 delta vs demo55 file-level (committed trees) ==="
echo "Item5 files (66d0170):"; git diff --name-only 762ca446eef26454f25ce2e95af8663b0412372d 66d01703a1f28e52743a0931dfbba0178956a480
echo "demo55@762ca44 same-named source files present:"; git ls-tree --name-only 762ca446eef26454f25ce2e95af8663b0412372d builds/demo55/ | grep -E 'world.js|game3.js|test3.mjs|cdp_test3|_built|index.html|lite.html'
echo "--- does demo55@762ca44 cdp == demo42 cdp? does it contain Item5 harness fixes? ---"
git show 762ca446eef26454f25ce2e95af8663b0412372d:builds/demo55/cdp_test3.mjs 2>/dev/null | grep -c 'walkUntilRealm\|crossToRealm' ; echo "demo55 cdp harness-fix markers above"
git show 66d01703a1f28e52743a0931dfbba0178956a480:builds/demo43/cdp_test3.mjs | grep -c 'walkUntilRealm\|crossToRealm'; echo "demo43 cdp markers above"
echo "=== DONE ==="
