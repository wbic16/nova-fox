#!/bin/bash
set +e
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
python3 ~/wikibox-repo/nova-fox/wiki-sync.py 1665 2>&1 | tail -5
echo "wiki_exit_pipeline_done"
echo "--- final verify ---"
cd ~/nf-repo; git fetch origin 2>&1 | tail -1
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "consumer_status=$(git -C ~/nf-consumer-ee1661 status --porcelain | wc -l) ship_status=$(git -C ~/nf-ship-ee1665 status --porcelain | wc -l) nfrepo_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo156_in_nfrepo=$([ -d ~/nf-repo/builds/demo156 ] && echo PRESENT || echo absent)"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '[:space:]')
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_last',d.get('number'),d.get('result'),'next',)" 2>/dev/null
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
cp ~/nova-fox-mcp/stress-runs/ee1664-k4/summary.json /tmp/c1661-stress-summary.json; echo "stress_summary_copied"
echo "=== WIKI+VERIFY DONE ==="
