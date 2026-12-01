#!/bin/bash
set +e
echo "=== CONSUMER EE1600 POST-SHIP VERIFY ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
SHIP_EE=$(cat /tmp/ship-ee1600-ee.txt 2>/dev/null); echo "SHIP_EE=$SHIP_EE"
cd ~/nf-repo || exit 1
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "nf_repo_demo126_index_sha=$(sha256sum builds/demo126/index.html)"
echo "nf_repo_demo126_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo126/index.html | sort | uniq -c
echo "ship_wt_status_count=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l)"
echo "queue_after:"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep 'builders_api_token' | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d ' \r')
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))"
echo "--- awsbox staging AFTER (final read-back) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1603/nova-fox.phext ~/fox-phext-launch/site/assets/1603/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1603/manifest.json; ls ~/fox-phext-launch/site/assets/ | tail -6; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -6' 2>&1 | grep -v cargo
echo "=== VERIFY DONE ==="
