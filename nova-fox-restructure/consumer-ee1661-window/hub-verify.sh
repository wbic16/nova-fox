#!/bin/bash
set +e
echo "=== CONSUMER EE1661 FINAL VERIFY ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
SHIP_EE=$(cat /tmp/ship-ee1661-ee.txt); echo "SHIP_EE=$SHIP_EE"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "consumer_status=$(git -C ~/nf-consumer-ee1661 status --porcelain | wc -l) ship_status=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l)"
echo "nf_repo_tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "materialized_demo156_present=$([ -d ~/nf-repo/builds/demo156 ] && echo YES || echo NO)"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '\r')
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),'building',d.get('building'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))"
echo "=== VERIFY DONE ==="
