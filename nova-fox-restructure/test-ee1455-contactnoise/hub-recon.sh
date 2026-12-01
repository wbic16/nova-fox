#!/bin/bash
set +e
echo "=== TEST EE1455 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "expected_head=c6cd3b2cc183ea1c5d1d475af540444ef7c0081a"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "expected_origin_exo=d80111da4e06dc61d92b0033f3c1f063c6542b24"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -4
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
echo "--- demo91 ---"
ls -d builds/demo91 2>&1
echo "index_sha=$(sha256sum builds/demo91/index.html 2>/dev/null)"
echo "expected_sha=50fb247b49b297c197646831ca6438442bec95d7cf3f3736f2767f363353c052"
echo "--- NF_SHIP_EE ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo91/index.html | sort | uniq -c
echo "nf_ship_ee_1440_count=$(grep -o 'NF_SHIP_EE:1440' builds/demo91/index.html | wc -l)"
echo "nf_ship_ee_total_stamped=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo91/index.html | wc -l)"
echo "--- verdict checks ---"
[ "$(git rev-parse HEAD)" = "c6cd3b2cc183ea1c5d1d475af540444ef7c0081a" ] && echo "HEAD_MATCH" || echo "HEAD_MISMATCH"
[ "$(git branch --show-current)" = "exo" ] && echo "BRANCH_MATCH" || echo "BRANCH_MISMATCH"
[ "$(git status --porcelain | grep -v '^??' | wc -l | tr -d ' ')" = "0" ] && echo "DIRTY_MATCH" || echo "DIRTY_MISMATCH"
[ "$(sha256sum builds/demo91/index.html | awk '{print $1}')" = "50fb247b49b297c197646831ca6438442bec95d7cf3f3736f2767f363353c052" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
echo "--- ports ---"
for p in 9582 9583 9584 9585 9586; do ss -ltn | grep -q ":$p " && echo "port $p BUSY" || echo "port $p FREE"; done
echo "=== RECON DONE ==="
