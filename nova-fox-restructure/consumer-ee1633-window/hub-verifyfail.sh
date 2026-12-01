#!/bin/bash
set +e
echo "=== CONSUMER EE1633 POST-FAILURE VERIFY (NO SHIP) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- cleanup materialized demo143 copy in nf-repo ---"
rm -rf ~/nf-repo/builds/demo143; echo "rm_exit=$?"
echo "demo143_in_nf_repo=$(ls -d ~/nf-repo/builds/demo143 2>/dev/null || echo ABSENT)"
cd ~/nf-repo || exit 1
echo "nf_repo_branch=$(git branch --show-current) nf_repo_head=$(git rev-parse HEAD) (producer branch state, left as-is)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "EXPECTED_UNCHANGED=a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4"
echo "consumer_wt_head=$(git -C ~/nf-consumer-ee1633 rev-parse HEAD) branch=$(git -C ~/nf-consumer-ee1633 branch --show-current) status=$(git -C ~/nf-consumer-ee1633 status --porcelain | wc -l)"
echo "consumer_branch_lsremote=$(git ls-remote origin consumer-ee1633)"
echo "--- jenkins after ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep 'builders_api_token:' | head -1 | sed 's/.*builders_api_token:[[:space:]]*//;s/[[:space:]]*$//')
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[[:space:]]/,"",$2); print $2}' | head -1)
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/128/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build128 result',d.get('result'),'duration_ms',d.get('duration'))"
echo "--- awsbox staging AFTER (must equal recon BEFORE: EE 1630 untouched) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 "sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1630/nova-fox.phext ~/fox-phext-launch/site/assets/1630/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1630/manifest.json; ls ~/fox-phext-launch/site/assets/ | tail -3; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -3" 2>&1 | grep -v cargo
echo "=== VERIFYFAIL DONE ==="
