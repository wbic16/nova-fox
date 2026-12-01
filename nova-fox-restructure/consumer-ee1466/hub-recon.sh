#!/bin/bash
set +e
echo "=== CONSUMER EE1466 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -6
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
echo "--- expected checks ---"
[ "$(git rev-parse HEAD)" = "613185187a4939273710bc6f79c08d1fd0461ac8" ] && echo "HEAD_MATCHES_6131851" || echo "HEAD_MISMATCH"
[ "$(git rev-parse origin/exo)" = "613185187a4939273710bc6f79c08d1fd0461ac8" ] && echo "ORIGIN_MATCHES_6131851" || echo "ORIGIN_MISMATCH"
echo "--- REBASE-NEEDED grep top-level *.md ---"
for f in *.md; do echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "--- demo92 (feature tree: THE STRATUM) ---"
echo "demo92_index_sha=$(sha256sum builds/demo92/index.html 2>/dev/null)"
echo "expected_index_sha=eacd0525b6cc90981115a8e9bae9539a4253635fdc3ea421d9e40a456502e725"
echo "demo92_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo92/index.html | sort | uniq -c
echo "demo92_title:"; grep -o "Nova Fox (EE[0-9]*)" builds/demo92/page3.html | head -3
echo "--- demo tree name availability ---"
ls builds/ | grep -E '^demo' | sort -V | tail -12
for d in ~/nf-repo ~/nf-*; do
  [ -d "$d/builds" ] || continue
  echo "worktree $d : demo92=$(ls -d $d/builds/demo92 2>/dev/null || echo absent) demo93=$(ls -d $d/builds/demo93 2>/dev/null || echo absent) demo94=$(ls -d $d/builds/demo94 2>/dev/null || echo absent)"
done
git worktree list 2>&1 | head -60
echo "--- jenkins ---"
TOKEN=$(sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt 2>/dev/null | head -1 | tr -d ' \r')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt 2>/dev/null | head -1 | tr -d ' \r'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job1466.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job1466.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports ---"
for p in 9578 9579 9580 9581 9582 9583 9584 9585 9586; do ss -ltn | grep -q ":$p " && echo "port $p BUSY" || echo "port $p FREE"; done
echo "--- awsbox staging + webroot BEFORE (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
