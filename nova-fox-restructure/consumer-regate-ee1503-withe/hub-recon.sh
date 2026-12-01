#!/bin/bash
set +e
echo "=== CONSUMER WITHE RE-GATE RECON START ==="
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
[ "$(git rev-parse HEAD)" = "2534bfef98af0fa06649786043af8390b479f1fe" ] && echo "HEAD_MATCHES_2534bfe" || echo "HEAD_MISMATCH"
[ "$(git rev-parse origin/exo)" = "2534bfef98af0fa06649786043af8390b479f1fe" ] && echo "ORIGIN_MATCHES_2534bfe" || echo "ORIGIN_MISMATCH"
echo "--- REBASE-NEEDED grep top-level *.md ---"
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f: $c"; TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "--- demo96 (feature tree: THE WITHE) ---"
echo "demo96_index_sha=$(sha256sum builds/demo96/index.html 2>/dev/null)"
echo "expected_index=09fd4595155197a08b4731da5a198eed8b2a5af1ed904a8447085f387c908e46"
echo "demo96_index_size=$(stat -c%s builds/demo96/index.html)"; echo "demo96_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | sort | uniq -c
echo "demo96_title:"; grep -o "Nova Fox (EE[0-9]*)" builds/demo96/page3.html | head -3
echo "--- demo tree availability ---"
ls builds/ | grep -E '^demo' | sort -V | tail -12
for d in ~/nf-repo ~/nf-*; do
  [ -d "$d/builds" ] || continue
  echo "worktree $d : demo96=$(ls -d $d/builds/demo96 2>/dev/null || echo absent) demo97=$(ls -d $d/builds/demo97 2>/dev/null || echo absent)"
done
git worktree list 2>&1 | head -80
[ -e builds/demo97 ] && echo "DEMO97_EXISTS" || echo "DEMO97_ABSENT"
echo "--- jenkins ---"
TOKEN=$(sudo -n sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt 2>/dev/null | head -1)
if [ -z "$TOKEN" ]; then TOKEN=$(sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt 2>/dev/null | head -1); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-regatewithe.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-regatewithe.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/99/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build99 result',d.get('result'),'duration_ms',d.get('duration'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports (9597 first, else next free in 959x) ---"
CHOSEN=""
for p in 9597 9598 9599 9590 9591 9592 9593 9594 9595 9596; do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; [ -z "$CHOSEN" ] && CHOSEN=$p; fi; done
echo "CHOSEN_PORT=$CHOSEN"; echo "$CHOSEN" > /tmp/nf-regatewithe-port.txt
echo "--- awsbox staging + webroot BEFORE (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
