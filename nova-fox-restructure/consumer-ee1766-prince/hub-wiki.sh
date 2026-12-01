#!/bin/bash
set +e
SHIP_EE=$(cat /tmp/ship-ee1766-ee.txt); echo "SHIP_EE=$SHIP_EE"
python3 ~/wikibox-repo/nova-fox/wiki-sync.py $SHIP_EE 2>&1 | tail -5
echo "wiki_done"
echo "--- final verify ---"
rm -rf ~/nf-repo/builds/demo174; echo "materialize_cleanup=$?"
cd ~/nf-repo; git fetch origin 2>&1 | tail -1
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "consumer_status=$(git -C ~/nf-consumer-ee1766 status --porcelain | wc -l) ship_status=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l) nfrepo_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo174_in_nfrepo=$([ -d ~/nf-repo/builds/demo174 ] && echo PRESENT || echo absent)"
TOKEN=$( { cat /root/ldap-credentials.txt 2>/dev/null || sudo -n cat /root/ldap-credentials.txt 2>/dev/null; } | awk -F: '/^builders_api_token:/{v=$2; gsub(/^[ \t]+|[ \t]+$/,"",v); print v}' )
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_last',d.get('number'),d.get('result'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo SLOT_VARIANTS_FINAL:; ls ~/fox-phext-launch/site/variants/; sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null' 2>&1 | grep -v cargo
echo "=== WIKI+VERIFY DONE ==="
