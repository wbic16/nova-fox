#!/bin/bash
set +e
SHIP_EE=$(cat /tmp/ship-ee1683-ee.txt); echo "SHIP_EE=$SHIP_EE"
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
python3 ~/wikibox-repo/nova-fox/wiki-sync.py $SHIP_EE 2>&1 | tail -5
echo "wiki_exit_pipeline_done"
echo "--- final verify ---"
cd ~/nf-repo; git fetch origin 2>&1 | tail -1
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "producer_status=$(git -C ~/nf-build-ee1679 status --porcelain | wc -l) consumer_status=$(git -C ~/nf-consumer-ee1683 status --porcelain | wc -l) ship_status=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l) nfrepo_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo158_in_nfrepo=$([ -d ~/nf-repo/builds/demo158 ] && echo PRESENT || echo absent)"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | grep '^builders_api_token:' | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '[:space:]')
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_last',d.get('number'),d.get('result'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
echo "=== WIKI+VERIFY DONE ==="
