#!/bin/bash
set +e
echo "=== CONSUMER EE1618 POST-SHIP VERIFY ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
SHIP_EE=$(cat /tmp/ship-ee1618-ee.txt 2>/dev/null); echo "SHIP_EE=$SHIP_EE"
echo "--- cleanup materialized demo135 copy in nf-repo (EE1611 precedent) ---"
rm -rf ~/nf-repo/builds/demo135; echo "rm_exit=$?"
echo "demo135_in_nf_repo=$(ls -d ~/nf-repo/builds/demo135 2>/dev/null || echo ABSENT)"
cd ~/nf-repo || exit 1
echo "nf_repo_branch=$(git branch --show-current) nf_repo_head=$(git rev-parse HEAD) (producer branch state, left as-is)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "consumer_wt_head=$(git -C ~/nf-consumer-ee1618 rev-parse HEAD) status=$(git -C ~/nf-consumer-ee1618 status --porcelain | wc -l)"
echo "ship_wt_head=$(git -C ~/nf-ship-ee$SHIP_EE rev-parse HEAD) status=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l)"
echo "ship_wt_demo135_NF:"; grep -o "NF_SHIP_EE:[0-9]*" ~/nf-ship-ee$SHIP_EE/builds/demo135/index.html | sort | uniq -c
echo "queue_after:"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep -o 'builders_api_token:[^[:space:]]*' | head -1 | cut -d: -f2- | tr -d '[:space:]')
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[[:space:]]/,"",$2); print $2}' | head -1)
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))"
echo "--- awsbox staging AFTER (final read-back) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 "sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/$SHIP_EE/nova-fox.phext ~/fox-phext-launch/site/assets/$SHIP_EE/nova-fox.phext.gz ~/fox-phext-launch/site/assets/$SHIP_EE/manifest.json; ls ~/fox-phext-launch/site/assets/ | tail -4; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -4" 2>&1 | grep -v cargo
echo "=== VERIFY DONE ==="
