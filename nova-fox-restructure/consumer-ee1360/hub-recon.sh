#!/bin/bash
set +e
echo "=== CONSUMER EE1360 RECON+UNIT START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
echo "tracked_count=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "--- REBASE-NEEDED grep repo md ---"
grep -r "REBASE-NEEDED" ~/nf-repo --include="*.md" 2>/dev/null | head -20; echo "grep_repo_done"
echo "--- REBASE-NEEDED grep hub home md ---"
grep -r "REBASE-NEEDED" ~ --include="*.md" --max-depth=3 2>/dev/null | grep -v nf-repo | head -20; echo "grep_home_done"
echo "--- stamp commit shape 0cd784f ---"
git log --oneline -5 0cd784f 2>&1 | head
git show --stat 0cd784f 2>&1 | head -60
echo "--- jenkins running check ---"
TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); b=d.get('builds',[])[:3]; print([(x.get('number'),x.get('url')) for x in b]); print('inQueue',d.get('inQueue'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'),'totalExecutors',d.get('totalExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])), [i.get('task',{}).get('name') for i in d.get('items',[])])" 2>&1
# last build status
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),'building',d.get('building'),'result',d.get('result'))" 2>&1
echo "--- awsbox staging current ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1; echo "aws_exit=$?"
echo "--- UNIT GATE demo73 ---"
cd ~/nf-repo/builds/demo73 || exit 1
node test3.mjs > /tmp/unit-ee1360.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1360.log | tail -5
tail -5 /tmp/unit-ee1360.log
echo "=== RECON+UNIT DONE ==="
