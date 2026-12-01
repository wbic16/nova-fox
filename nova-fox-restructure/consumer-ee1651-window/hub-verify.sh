#!/bin/bash
set +e
echo "=== CONSUMER EE1651 FINAL VERIFY ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "consumer_wt: head=$(git -C ~/nf-consumer-ee1651 rev-parse HEAD) status=$(git -C ~/nf-consumer-ee1651 status --porcelain | wc -l)"
SHIP_EE=$(cat /tmp/ship-ee1651-ee.txt)
echo "ship_wt: head=$(git -C ~/nf-ship-ee$SHIP_EE rev-parse HEAD) status=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l)"
echo "nf_repo_tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l) demo153_materialized=$([ -d ~/nf-repo/builds/demo153 ] && echo YES || echo NO)"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '\r')
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))"
echo "console132_bytes=$(wc -c < /tmp/e2e132-console.txt)"
grep -E "E2E-SUMMARY" /tmp/e2e132-console.txt
echo "=== VERIFY DONE ==="
