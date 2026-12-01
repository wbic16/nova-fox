#!/bin/bash
set +e
echo "=== CONSUMER EE1579 QG-S1 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_HEAD=33aeda0163a5137d60683a2bbd55649aef4dad14"
echo "HEAD_MATCH: $([ "$(git rev-parse HEAD)" = "33aeda0163a5137d60683a2bbd55649aef4dad14" ] && echo YES || echo NO)"
git log --oneline -4
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "--- REBASE-NEEDED grep top-level *.md ---"
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "--- producer branch ---"
echo "lsremote_producer=$(git ls-remote origin ee1576-qg-s1-seren)"
echo "EXPECTED_PRODUCER=30de59d0dbfe9b4269f87f5e805017ad345c9a8b"
echo "producer_worktree_head=$(git -C ~/nf-qg-s1 rev-parse HEAD 2>&1)"
echo "--- worktrees ---"
git worktree list
echo "--- demo trees across ALL worktrees ---"
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do echo "WT $wt:"; ls "$wt/builds" 2>/dev/null | grep -E '^demo' | sort -V | tail -3; done
echo "--- demo dirs on exo head tree ---"
git ls-tree --name-only origin/exo builds/ | grep -E 'demo' | sort -V | tail -5
echo "--- remote branches with demo112/demo113 ---"
for b in $(git ls-remote --heads origin | awk '{print $2}'); do echo "branch $b"; done | head -30
echo "demo112_in_producer_branch:"; git ls-tree --name-only origin/ee1576-qg-s1-seren builds/ 2>/dev/null | grep -E 'demo11[0-9]' | sort -V
echo "--- head demo111 stamp ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo111/index.html | sort | uniq -c
echo "demo111_files_at_head=$(git ls-tree -r --name-only origin/exo builds/demo111 | wc -l)"
echo "--- delta-base demo111 vs head demo111 differing files (stamp expectation) ---"
git diff --name-only 3aee7e45fc354952e9fa63da630b344d7b568533 origin/exo -- builds/demo111 | head -70
echo "--- producer delta files vs base (builds/demo112) ---"
git diff --name-only 3aee7e45fc354952e9fa63da630b344d7b568533 origin/ee1576-qg-s1-seren -- builds/demo112 | head -40
echo "--- harness port logic in demo111 cdp_test3.mjs ---"
grep -n "PORT\|9605\|port" builds/demo111/cdp_test3.mjs | head -20
echo "--- jenkins ---"
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1579.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1579.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports ---"
for p in 9605 9606 9607 9608 9609 9610 9611 9612 9613; do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
