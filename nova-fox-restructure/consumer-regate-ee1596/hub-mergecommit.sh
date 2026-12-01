#!/bin/bash
set +e
echo "=== CONSUMER REGATE EE1596 LAND COMMIT+PUSH START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1596 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo124 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo124=$(git diff --cached --name-only | grep -v '^builds/demo124/' | wc -l)"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo124: consumer re-gate EE1596 - THE MESA + F-GAME-88 D1 + F-GAME-77 XS-1 (carried from head demo120 at 3f396ea) with harness-only delta from ee1595-harness-d1-fix 911f776: cdp_test3.mjs clean-UI check updated to D1 behaviour" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "--- ff nf-repo ---"
cd ~/nf-repo && git fetch origin exo 2>&1
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" = "0" ]; then git merge --ff-only origin/exo 2>&1; echo "ff_exit=$?"; else echo "NF_REPO_DIRTY_SKIP_FF"; git status --porcelain | head; fi
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "consumer_wt_status=$(git -C ~/nf-consumer-ee1596 status --porcelain | wc -l)"
echo "=== LAND COMMIT+PUSH DONE ==="
