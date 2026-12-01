#!/bin/bash
set +e
echo "=== CONSUMER EE1563 FGAME87 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo ee1555-hum-cue 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "lsremote_hum=$(git ls-remote origin ee1555-hum-cue)"
git log --oneline -4
echo "EXPECTED_HEAD=5636c505d12d21b0c5cba785d692f0c14529dbb4"
echo "HEAD_MATCH: $([ "$(git rev-parse HEAD)" = "5636c505d12d21b0c5cba785d692f0c14529dbb4" ] && echo YES || echo NO)"
echo "ORIGIN_MATCH: $([ "$(git rev-parse origin/exo)" = "5636c505d12d21b0c5cba785d692f0c14529dbb4" ] && echo YES || echo NO)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "--- REBASE-NEEDED grep top-level *.md ---"
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f: $c"; TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "--- hum branch commit checks ---"
echo "hum_commit=$(git rev-parse origin/ee1555-hum-cue 2>/dev/null)"
echo "EXPECTED_HUM=ebe0ef45d4e58e3be7cb693d0ce72f09caf4da3a"
echo "hum_parent=$(git rev-parse origin/ee1555-hum-cue^ 2>/dev/null)"
echo "EXPECTED_PARENT=2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b"
echo "--- worktrees ---"
git worktree list
echo "--- demo trees on exo head ---"
ls builds/ | grep -E '^demo' | sort -V | tail -8
echo "demo108_on_exo: $([ -e builds/demo108 ] && echo EXISTS || echo ABSENT)"
echo "demo107_index_sha=$(sha256sum builds/demo107/index.html 2>/dev/null)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo107/index.html | sort | uniq -c
echo "--- demo trees across ALL hub worktrees ---"
for wt in $(git worktree list --porcelain | grep '^worktree ' | awk '{print $2}'); do echo "WT $wt:"; ls "$wt/builds" 2>/dev/null | grep -E '^demo1(0[5-9]|1[0-9])$' | sort -V; done
echo "--- hum worktree tree check ---"
ls ~/nf-ee1555-hum/builds 2>/dev/null | grep -E '^demo' | sort -V
echo "hum_demo106_sha_game3=$(sha256sum ~/nf-ee1555-hum/builds/demo106/game3.js 2>/dev/null)"
echo "--- jenkins ---"
TOKEN=$(sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt 2>/dev/null | head -1)
if [ -z "$TOKEN" ]; then TOKEN=$(sudo -n sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt 2>/dev/null | head -1); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1563.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1563.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports ---"
CHOSEN=""
for p in 9605 9606 9607 9608 9609 9610 9611 9612; do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; [ -z "$CHOSEN" ] && CHOSEN=$p; fi; done
echo "CHOSEN_PORT=$CHOSEN"; echo "$CHOSEN" > /tmp/nf-ee1563-port.txt
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
