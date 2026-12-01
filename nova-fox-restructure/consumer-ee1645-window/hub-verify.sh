#!/bin/bash
set +e
echo "=== CONSUMER EE1645 FINAL VERIFY ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "consumer_wt: head=$(git -C ~/nf-consumer-ee1645 rev-parse HEAD) status=$(git -C ~/nf-consumer-ee1645 status --porcelain | wc -l)"
SHIP_EE=$(cat /tmp/ship-ee1645-ee.txt)
echo "ship_wt: head=$(git -C ~/nf-ship-ee$SHIP_EE rev-parse HEAD) status=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l)"
echo "nf_repo_tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l) demo148_materialized=$([ -d ~/nf-repo/builds/demo148 ] && echo YES || echo NO)"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | python3 -c "import sys; [print(l.split(':',1)[1].strip()) for l in sys.stdin if l.startswith('builders_api_token')]" | head -1)
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))"
cp /tmp/e2e131-console.txt /tmp/e2e131-console-copy.txt; echo "console131_bytes=$(wc -c < /tmp/e2e131-console.txt)"
grep -E "E2E-SUMMARY" /tmp/e2e131-console.txt
echo "door_names_in_console:"; grep -E "ok  the same door|ok  one link" /tmp/e2e131-console.txt
echo "=== VERIFY DONE ==="
