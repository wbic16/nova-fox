#!/bin/bash
set +e
echo "=== CONSUMER REGATE EE1577 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -4
echo "EXPECTED_HEAD=3aee7e45fc354952e9fa63da630b344d7b568533"
echo "HEAD_MATCH: $([ "$(git rev-parse HEAD)" = "3aee7e45fc354952e9fa63da630b344d7b568533" ] && echo YES || echo NO)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "--- REBASE-NEEDED grep top-level *.md ---"
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f: $c"; TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "--- demo111 ---"
echo "demo111_index_sha=$(sha256sum builds/demo111/index.html 2>/dev/null)"
echo "EXPECTED_SHA=4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213"
echo "demo110_index_sha=$(sha256sum builds/demo110/index.html 2>/dev/null)"
cmp -s builds/demo110/index.html builds/demo111/index.html && echo "DEMO111_EQ_DEMO110: YES" || echo "DEMO111_EQ_DEMO110: NO"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo111/index.html | sort | uniq -c
grep -o "Nova Fox (EE[0-9]*)" builds/demo111/page3.html | head -3
ls builds/ | grep -E '^demo' | sort -V | tail -6
echo "--- jenkins ---"
TOKEN=$( (cat /root/ldap-credentials.txt 2>/dev/null || sudo -n cat /root/ldap-credentials.txt 2>/dev/null) | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '\r ')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1577.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1577.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports ---"
CHOSEN=""
for p in 9605 9606 9607 9608 9609 9610 9611 9612; do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; [ -z "$CHOSEN" ] && CHOSEN=$p; fi; done
echo "CHOSEN_PORT=$CHOSEN"; echo "$CHOSEN" > /tmp/nf-ee1577-port.txt
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_exit=$?"
echo "=== RECON DONE ==="
