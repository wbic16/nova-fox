#!/bin/bash
set +e
echo "=== CONSUMER EE1438 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
echo "--- REBASE-NEEDED grep top-level *.md ---"
for f in *.md; do echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "--- expected head check ---"
[ "$(git rev-parse HEAD)" = "d941342774b2769d79ab49fb76e247370370e5e8" ] && echo "HEAD_MATCHES_d941342" || echo "HEAD_MISMATCH"
echo "parent=$(git rev-parse HEAD^)"
echo "--- undercut in head ---"
git show --stat HEAD | head -8
echo "--- feature branches ---"
echo "f50_local:"; git rev-parse purge-barrow-name 2>&1
echo "f50_origin:"; git ls-remote origin purge-barrow-name
echo "f52_local:"; git rev-parse portal-routing-f52 2>&1; git log --oneline -3 portal-routing-f52 2>&1
echo "f52_origin:"; git ls-remote origin portal-routing-f52; echo "(empty above = hub-local only, expected)"
echo "f51_local:"; git rev-parse accel-motion 2>&1
echo "f51_origin:"; git ls-remote origin accel-motion
git log --oneline -5 accel-motion 2>&1
echo "--- worktrees ---"
git worktree list 2>&1 | head -40
for d in ~/nf-hallname ~/nf-portal52 ~/nf-accel; do echo "== $d"; git -C $d rev-parse HEAD 2>&1; git -C $d status --porcelain | head -5; done
echo "--- producer tree bases present? ---"
ls ~/nf-hallname/builds/ 2>/dev/null; ls ~/nf-portal52/builds/ 2>/dev/null; ls ~/nf-accel/builds/ 2>/dev/null
ls ~/nf-hallname/builds/demo83/PLAN.md ~/nf-hallname/builds/demo82/PLAN.md 2>&1
echo "--- demo tree availability ---"
ls builds/ | grep -E '^demo' | sort -V | tail -8
for d in ~/nf-repo ~/nf-*; do
  [ -d "$d/builds" ] || continue
  echo "worktree $d : demo85=$(ls -d $d/builds/demo85 2>/dev/null || echo absent) demo86=$(ls -d $d/builds/demo86 2>/dev/null || echo absent) demo87=$(ls -d $d/builds/demo87 2>/dev/null || echo absent)"
done
echo "demo85_index_sha=$(sha256sum builds/demo85/index.html 2>/dev/null)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo85/index.html | sort | uniq -c
echo "--- jenkins ---"
TOKEN=$(grep 'builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/.*builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep 'builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/.*builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job1438.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job1438.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports ---"
for p in 9576 9577 9578 9579 9580; do ss -ltn | grep -q ":$p " && echo "port $p BUSY" || echo "port $p FREE"; done
echo "--- awsbox staging + webroot BEFORE (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
