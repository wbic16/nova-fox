#!/bin/bash
set +e
echo "=== TEST EE1463 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "expected_head=613185187a4939273710bc6f79c08d1fd0461ac8"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -4
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
echo "--- demo92 ---"
ls -d builds/demo92 2>&1
echo "index_sha=$(sha256sum builds/demo92/index.html 2>/dev/null)"
echo "expected_sha=eacd0525b6cc90981115a8e9bae9539a4253635fdc3ea421d9e40a456502e725"
echo "--- NF_SHIP_EE ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo92/index.html | sort | uniq -c
echo "nf_ship_ee_1458_count=$(grep -o 'NF_SHIP_EE:1458' builds/demo92/index.html | wc -l)"
echo "nf_ship_ee_total_stamped=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo92/index.html | wc -l)"
echo "--- REBASE-NEEDED ---"
echo "rebase_needed_count=$(grep -l 'REBASE-NEEDED' *.md 2>/dev/null | wc -l; grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l)"
grep -n "REBASE-NEEDED" *.md 2>/dev/null; echo "rebase_grep_exit=$?"
echo "--- verdict checks ---"
[ "$(git rev-parse HEAD)" = "613185187a4939273710bc6f79c08d1fd0461ac8" ] && echo "HEAD_MATCH" || echo "HEAD_MISMATCH"
[ "$(git branch --show-current)" = "exo" ] && echo "BRANCH_MATCH" || echo "BRANCH_MISMATCH"
[ "$(git status --porcelain | grep -v '^??' | wc -l | tr -d ' ')" = "0" ] && echo "DIRTY_MATCH" || echo "DIRTY_MISMATCH"
[ "$(sha256sum builds/demo92/index.html | awk '{print $1}')" = "eacd0525b6cc90981115a8e9bae9539a4253635fdc3ea421d9e40a456502e725" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
LSR=$(git ls-remote origin exo | awk '{print $1}')
[ "$LSR" = "613185187a4939273710bc6f79c08d1fd0461ac8" ] && echo "LSREMOTE_MATCH" || echo "LSREMOTE_MISMATCH lsremote=$LSR"
[ "$(git rev-parse origin/exo)" = "613185187a4939273710bc6f79c08d1fd0461ac8" ] && echo "ORIGIN_MATCH" || echo "ORIGIN_MISMATCH origin=$(git rev-parse origin/exo)"
echo "--- Jenkins ---"
TOKEN=$(sudo grep "builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d ' \r')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(grep "builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d ' \r'); fi
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; else echo "TOKEN_LEN:${#TOKEN}"; curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); lb=d.get('lastBuild') or {}; print('lastBuild_number', lb.get('number')); print('lastBuild_url', lb.get('url')); print('nextBuildNumber', d.get('nextBuildNumber'))"; curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild_result', d.get('result'), 'building', d.get('building'), 'number', d.get('number'))"; fi
echo "--- ports ---"
for p in 9582 9583 9584 9585 9586; do ss -ltn | grep -q ":$p " && echo "port $p BUSY" || echo "port $p FREE"; done
echo "=== RECON DONE ==="
