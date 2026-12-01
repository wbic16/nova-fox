#!/bin/bash
set +e
echo "=== CONSUMER EE1450 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
git fetch origin player-identity-build ee1440-phantom-f44 2>&1; echo "fetch2_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -4
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
echo "--- REBASE-NEEDED grep top-level *.md ---"
for f in *.md; do echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "--- expected head check ---"
[ "$(git rev-parse HEAD)" = "d80111da4e06dc61d92b0033f3c1f063c6542b24" ] && echo "HEAD_MATCHES_d80111d" || echo "HEAD_MISMATCH"
echo "parent=$(git rev-parse HEAD^)"
echo "--- branches / worktrees ---"
git branch -a | grep -E 'player-identity|ee1427|phantom|exo' | head -10
git worktree list 2>&1 | head -40
echo "identity_wt_head=$(git -C ~/nf-identity-build rev-parse HEAD 2>&1)"
git -C ~/nf-identity-build status --porcelain | head -5; echo "identity_status_done"
echo "identity_branch_local=$(git rev-parse player-identity-build 2>&1)"
echo "identity_origin=$(git ls-remote origin player-identity-build)"
echo "ee1427_wt_head=$(git -C ~/nf-ee1427 rev-parse HEAD 2>&1) branch=$(git -C ~/nf-ee1427 branch --show-current 2>&1)"
git -C ~/nf-ee1427 status --porcelain | head -5; echo "ee1427_status_done"
echo "ee1427_origin=$(git ls-remote origin ee1427-fixes) (empty = local only, expected)"
git -C ~/nf-ee1427 log --oneline -4 2>&1
echo "phantom_wt_head=$(git -C ~/nf-phantom rev-parse HEAD 2>&1) branch=$(git -C ~/nf-phantom branch --show-current 2>&1)"
git -C ~/nf-phantom status --porcelain | head -5; echo "phantom_status_done"
echo "phantom_origin=$(git ls-remote origin ee1440-phantom-f44)"
git -C ~/nf-phantom log --oneline -6 2>&1
echo "--- base/intermediate objects resolvable? ---"
for spec in "nf-repo e0411b22d11b66425a55ac40ac98f8c52a2e86f0" "nf-repo cb394e900a8b3f3873967a65a3d466e0da1d40d8"; do set -- $spec; git -C ~/$1 cat-file -t $2 2>&1 | sed "s/^/$1 $2 /"; done
git -C ~/nf-identity-build cat-file -t e0411b22d11b66425a55ac40ac98f8c52a2e86f0 2>&1 | sed 's/^/identity_wt e0411b2 /'
for c in f5511e3b5cd9223bb852005e73608cc3ef8f40d3 d28ccb5 1bc8826; do git -C ~/nf-ee1427 cat-file -t $c 2>&1 | sed "s/^/ee1427 $c /"; git -C ~/nf-ee1427 rev-parse $c 2>&1 | sed "s/^/ee1427_full $c /"; done
git -C ~/nf-ee1427 rev-parse d28ccb5 1bc8826 2>&1
for c in 46d8aab 1eb0e61 ed06e20 22dff5d; do git -C ~/nf-phantom rev-parse $c 2>&1 | sed "s/^/phantom_full $c /"; done
echo "--- producer tree listings ---"
echo "identity builds:"; ls ~/nf-identity-build/builds/ 2>/dev/null
echo "identity demo86 present?"; ls -d ~/nf-identity-build/builds/demo86 2>/dev/null || echo absent
echo "ee1427 builds:"; ls ~/nf-ee1427/builds/ 2>/dev/null
echo "phantom builds:"; ls ~/nf-phantom/builds/ 2>/dev/null
echo "--- phantom feature delta file list (1eb0e61..22dff5d) ---"
git -C ~/nf-phantom diff --stat 1eb0e61 22dff5d -- builds/demo89 2>&1 | tail -12
echo "--- phantom stack repin commit (46d8aab..1eb0e61) ---"
git -C ~/nf-phantom diff --stat 46d8aab 1eb0e61 2>&1 | tail -6
git -C ~/nf-phantom show 1eb0e61 -- builds/demo89/test3.mjs 2>&1 | head -40
echo "--- identity delta file list (e0411b2 demo86 -> 500900f demo87) ---"
git -C ~/nf-identity-build diff --stat e0411b22d11b66425a55ac40ac98f8c52a2e86f0 500900f -- builds/demo87 builds/demo86 2>&1 | tail -15
echo "--- demo tree availability (demo90 must be absent everywhere) ---"
ls builds/ | grep -E '^demo' | sort -V | tail -8
for d in ~/nf-repo ~/nf-*; do
  [ -d "$d/builds" ] || continue
  echo "worktree $d : demo88=$(ls -d $d/builds/demo88 2>/dev/null || echo absent) demo89=$(ls -d $d/builds/demo89 2>/dev/null || echo absent) demo90=$(ls -d $d/builds/demo90 2>/dev/null || echo absent)"
done
echo "--- head tree demo88 in nf-repo ---"
echo "demo88_index_sha=$(sha256sum builds/demo88/index.html 2>/dev/null)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo88/index.html | sort | uniq -c
echo "demo88_cdp_sha=$(sha256sum builds/demo88/cdp_test3.mjs)"
grep -n 'slopeOut.trim()' builds/demo88/cdp_test3.mjs | head -3
echo "demo86_cdp_sha=$(sha256sum builds/demo86/cdp_test3.mjs)"
echo "demo87_cdp_sha=$(sha256sum ~/nf-identity-build/builds/demo87/cdp_test3.mjs 2>/dev/null)"
echo "ee1427_demo88_cdp_sha=$(sha256sum ~/nf-ee1427/builds/demo88/cdp_test3.mjs 2>/dev/null)"
echo "phantom_demo89_cdp_sha=$(sha256sum ~/nf-phantom/builds/demo89/cdp_test3.mjs 2>/dev/null)"
echo "--- jenkins ---"
TOKEN=$(grep 'builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token: *//;s/ *$//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep 'builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token: *//;s/ *$//'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job1450.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job1450.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports ---"
for p in 9581 9582 9583 9584 9585; do ss -ltn | grep -q ":$p " && echo "port $p BUSY" || echo "port $p FREE"; done
echo "--- awsbox staging + webroot BEFORE (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_exit=$?"
echo "=== RECON DONE ==="
