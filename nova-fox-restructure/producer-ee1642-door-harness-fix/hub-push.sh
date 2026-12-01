#!/bin/bash
set +e
echo "=== PRODUCER EE1642 DOOR-HARNESS-FIX COMMIT+PUSH ==="
cd ~/nf-producer-ee1642-doorfix || exit 1
EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
BRANCH="ee${EE_NOW}-door-harness-fix"
echo "now=$(date -Is) EE_NOW=$EE_NOW BRANCH=$BRANCH"
echo "exo_before=$(git ls-remote origin exo)"
echo "branch_remote_before=$(git ls-remote origin $BRANCH)"
git checkout -b "$BRANCH" 2>&1; echo "checkout_exit=$?"
git add builds/demo147 2>&1; echo "add_exit=$?"
echo "staged_files=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo147=$(git diff --cached --name-only | grep -vc '^builds/demo147/')"
echo "staged_snapshot_paths=$(git diff --cached --name-only | grep -c 'assets/[0-9]')"
git diff --cached --name-only | grep -v '^builds/demo147/assets' | head -20
git commit -m "demo147: standing-door return-leg harness fix (EE 1641 diagnosis, harness-only) - demo146 copied via copy-tree.sh (0 snapshot dirs carried), ONE file changed: cdp_test3.mjs line 851's relative pi turn (stale pre-F52 assumption: arrival already faces the return ring since F-GAME-52) replaced with the portal-regression face-the-ring absolute atan2 aim; doorSnap state logging added before the return aim and ~5s into the return walk; both check lines byte-identical, no game code touched, no assertion weakened; build regenerated assets/1630 snapshot, index.html byte-identical to demo146 (671ebc18), NF_SHIP_EE:1630 inherited exactly 1x, NOT stamped; unit 2311/0; focused standing-door probe: control (demo146, old pi line) arrival dot=1, post-pi dot=-1, distance-to-ring 2.98->9.53->18.42->26.71 strictly increasing then link folds; fixed x2 return crossings crosses=2 same linkId in 12.4s and 4.9s" 2>&1; echo "commit_exit=$?"
COMMIT=$(git rev-parse HEAD)
echo "COMMIT=$COMMIT"
echo "commit_files=$(git show --name-only --format= $COMMIT | grep -c .) snapshot_in_commit=$(git show --name-only --format= $COMMIT | grep -c 'assets/[0-9]')"
git push origin "$BRANCH" 2>&1; echo "push_exit=$?"
echo "lsremote_branch=$(git ls-remote origin $BRANCH)"
echo "exo_after=$(git ls-remote origin exo)"
echo "wt_status_lines=$(git status --porcelain | wc -l)"
echo "index_sha_final=$(sha256sum builds/demo147/index.html)"
echo "cdp_sha_final=$(sha256sum builds/demo147/cdp_test3.mjs)"
echo "BRANCH_FINAL=$BRANCH"
echo "=== PUSH DONE ==="
