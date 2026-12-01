#!/bin/bash
set +e
echo "=== CONSUMER EE1638 POST-GATE STATE ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "local_exo=$(git rev-parse exo)"
rm -rf ~/nf-repo/builds/demo145; echo "materialized_copy_removed=$([ -d ~/nf-repo/builds/demo145 ] && echo NO || echo YES)"
echo "nf_repo_tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "nf_repo_branch=$(git branch --show-current) head=$(git rev-parse HEAD)"
cd ~/nf-consumer-ee1638 && echo "consumer_wt_head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l) lsremote_branch=$(git ls-remote origin consumer-ee1638)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo145/index.html | sort | uniq -c
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep 'api_token' | head -1 | cut -d: -f2 | tr -d '[:space:]')
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))"
echo "--- awsbox staging + webroot AFTER (must equal BEFORE: EE 1630) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/1630/nova-fox.phext ~/fox-phext-launch/site/assets/1630/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/ | tail -3; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -3' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== POST-GATE STATE DONE ==="
