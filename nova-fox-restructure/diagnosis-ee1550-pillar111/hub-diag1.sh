#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== RECON EE1550 ==="
date -Is; python3 -c "import time; n=int(time.time()); print('EE_NOW', (n-1795327200)//420+1, 'unix', n)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "ls_remote:"; git ls-remote origin exo
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -40
git log --oneline -5
echo "--- REBASE-NEEDED top-level md ---"
total=0; for f in *.md; do [ -f "$f" ] && c=$(grep -c "REBASE-NEEDED" "$f"); echo "$f $c"; total=$((total+c)); done; echo "REBASE_TOTAL=$total"
echo "--- demo102 index ---"
ls -l builds/demo102/index.html; sha256sum builds/demo102/index.html; wc -c builds/demo102/index.html
sha256sum builds/demo102/cdp_test3.mjs builds/demo101/cdp_test3.mjs
echo "--- Jenkins 111 ---"
TOKEN=$(sudo -n awk -F': *' '/^builders_api_token:/{print $2}' /root/ldap-credentials.txt 2>/dev/null | tr -d ' \r\n')
if [ -z "$TOKEN" ]; then TOKEN=$(awk -F': *' '/^builders_api_token:/{print $2}' /root/ldap-credentials.txt 2>/dev/null | tr -d ' \r\n'); fi
echo "token_len=${#TOKEN}"
BASE=http://100.88.154.1:8080
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/111/consoleText" > /tmp/diag1550-111.txt
echo "build111 lines=$(wc -l < /tmp/diag1550-111.txt) bytes=$(wc -c < /tmp/diag1550-111.txt)"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/111/api/json" > /tmp/diag1550-111.json
python3 -c "import json; d=json.load(open('/tmp/diag1550-111.json')); print(' api', d.get('number'), d.get('result'), 'duration_ms', d.get('duration')); acts=d.get('actions',[]); ps=[a.get('parameters',[]) for a in acts if a.get('parameters')]; print(' params', [(p.get('name'),p.get('value')) for p in (ps[0] if ps else [])])"
echo "--- fox vision section (grep -n context) ---"
grep -n "fox vision" /tmp/diag1550-111.txt
echo "--- lines around FAIL ---"
grep -n "out of phase" /tmp/diag1550-111.txt
ln=$(grep -n "out of phase" /tmp/diag1550-111.txt | head -1 | cut -d: -f1); echo "fail_line=$ln"; sed -n "$((ln-30)),$((ln+30))p" /tmp/diag1550-111.txt | cat -n
echo "--- E2E summary ---"
grep -n "E2E\|passed\|FAIL" /tmp/diag1550-111.txt | tail -30
echo "=== DONE ==="
