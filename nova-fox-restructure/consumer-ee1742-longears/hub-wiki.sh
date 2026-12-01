#!/bin/bash
set +e
SHIP_EE=$(cat /tmp/ship-ee1742-ee.txt); echo "SHIP_EE=$SHIP_EE"
python3 ~/wikibox-repo/nova-fox/wiki-sync.py $SHIP_EE 2>&1 | tail -5
echo "wiki_done"
echo "--- final verify ---"
rm -rf ~/nf-repo/builds/demo170; echo "materialize_cleanup=$?"
cd ~/nf-repo; git fetch origin 2>&1 | tail -1
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "consumer_status=$(git -C ~/nf-consumer-ee1742 status --porcelain | wc -l) ship_status=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l) nfrepo_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo170_in_nfrepo=$([ -d ~/nf-repo/builds/demo170 ] && echo PRESENT || echo absent)"
TOKEN=$(python3 -c "
import subprocess
try: raw=open('/root/ldap-credentials.txt').read()
except Exception: raw=subprocess.run(['sudo','-n','cat','/root/ldap-credentials.txt'],capture_output=True,text=True).stdout
for line in raw.splitlines():
    if 'builders_api_token:' in line:
        print(line.split('builders_api_token:',1)[1].strip()); break
")
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_last',d.get('number'),d.get('result'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo SLOT_VARIANTS_FINAL:; ls ~/fox-phext-launch/site/variants/; sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null' 2>&1 | grep -v cargo
echo "=== WIKI+VERIFY DONE ==="
