#!/bin/bash
set +e
echo "=== CONSUMER EE1693 FINALIZE (gate-blocked) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- failure context from #138 console ---"
grep -a -B4 -A4 "strike hint: re-entering the encounter raises the cap again" /tmp/e2e-ee1693-console.txt | head -40
grep -a "E2E-SUMMARY" /tmp/e2e-ee1693-console.txt | tail -2
echo "--- cleanup materialized copy ---"
rm -rf ~/nf-repo/builds/demo160; echo "demo160_in_nfrepo=$([ -d ~/nf-repo/builds/demo160 ] && echo PRESENT || echo absent)"
echo "--- final state ---"
cd ~/nf-repo; git fetch origin 2>&1 | tail -1
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "producer_status=$(git -C ~/nf-build-ee1690 status --porcelain | wc -l) consumer_status=$(git -C ~/nf-consumer-ee1693 status --porcelain | wc -l) nfrepo_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | grep '^builders_api_token:' | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '[:space:]')
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_last',d.get('number'),d.get('result'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
echo "--- awsbox staging/webroot AFTER (must equal BEFORE: staging EE1685, webroot EE1654) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; sha256sum ~/fox-phext-launch/install.sh; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null' 2>&1 | grep -v cargo
echo "=== FINALIZE DONE ==="
