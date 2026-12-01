#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== RECON EE1539 ==="
date -Is; python3 -c "import time; n=int(time.time()); print('EE_NOW', (n-1795327200)//420+1)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "ls_remote:"; git ls-remote origin exo
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -40
echo "--- REBASE-NEEDED top-level md ---"
total=0; for f in *.md; do [ -f "$f" ] && c=$(grep -c "REBASE-NEEDED" "$f"); echo "$f $c"; total=$((total+c)); done; echo "REBASE_TOTAL=$total"
echo "--- demo100 index ---"
ls -l builds/demo100/index.html; sha256sum builds/demo100/index.html; wc -c builds/demo100/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo100/index.html | sort | uniq -c
grep -o "NF_SHIP_EE" builds/demo100/index.html | wc -l
echo "--- demo99 vs demo100 presence ---"
ls -d builds/demo99 builds/demo100 2>&1
echo "--- diff 0cc9027..HEAD builds/demo100 ---"
git diff --stat 0cc9027b9e1162e278384f63aa605745214ad86e..HEAD -- builds/demo100/ ; echo "diff_exit=$?"
git log --oneline -5
echo "--- Jenkins fetch 107/108 ---"
TOKEN=$(sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt 2>/dev/null | head -1)
if [ -z "$TOKEN" ]; then TOKEN=$(sudo sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt 2>/dev/null | head -1); fi
echo "token_len=${#TOKEN}"
BASE=http://100.88.154.1:8080
for BN in 107 108; do
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/consoleText" > /tmp/diag1539-$BN.txt
  echo "build $BN lines=$(wc -l < /tmp/diag1539-$BN.txt) bytes=$(wc -c < /tmp/diag1539-$BN.txt) md5=$(md5sum /tmp/diag1539-$BN.txt | cut -d' ' -f1)"
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" > /tmp/diag1539-$BN.json
  python3 -c "import json; d=json.load(open('/tmp/diag1539-$BN.json')); print(' api', d.get('number'), d.get('result'), 'duration', d.get('duration')); print(' params', [(a.get('name'),a.get('value')) for a in (d.get('actions',[{}])[0].get('parameters',[]) if d.get('actions') else [])])" 2>&1
done
echo "=== DONE ==="
