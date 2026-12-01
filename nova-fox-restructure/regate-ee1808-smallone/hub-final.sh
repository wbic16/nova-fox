#!/bin/bash
set +e
echo "=== CONSUMER EE1805 FINAL VERIFY (BLOCKED build, no stamp/stage) ==="
rm -rf ~/nf-repo/builds/demo180; echo "materialize_cleanup=$?"
cd ~/nf-repo; git fetch origin 2>&1 | tail -1
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "consumer_status=$(git -C ~/nf-consumer-ee1805 status --porcelain | wc -l) nfrepo_dirty=$(git status --porcelain | grep -v '^??' | wc -l) nfrepo_status_total=$(git status --porcelain | wc -l)"
echo "demo180_in_nfrepo=$([ -d ~/nf-repo/builds/demo180 ] && echo PRESENT || echo absent)"
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | awk '{print $2}')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | awk '{print $2}'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_last',d.get('number'),d.get('result'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/158/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('baseline158',d.get('number'),d.get('result'))"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo SLOT_AFTER_BLOCK:; sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo SLOT_VARIANTS_FINAL:; ls ~/fox-phext-launch/site/variants/; for ee in 1405 1659; do echo "variant $ee index=$(sha256sum ~/fox-phext-launch/site/variants/$ee/index.html 2>/dev/null | cut -d" " -f1) full=$(sha256sum ~/fox-phext-launch/site/variants/$ee/nova-fox-full.html 2>/dev/null | cut -d" " -f1) files=$(find ~/fox-phext-launch/site/variants/$ee -type f | wc -l)"; done; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null' 2>&1 | grep -v cargo
echo "=== FINAL VERIFY DONE ==="
