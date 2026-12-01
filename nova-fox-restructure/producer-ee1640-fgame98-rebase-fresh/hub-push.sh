#!/bin/bash
set +e
echo "=== PRODUCER EE1640 F98-FRESH COMMIT+PUSH ==="
cd ~/nf-producer-ee1640-f98fresh || exit 1
EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
BRANCH="ee${EE_NOW}-fgame98-rebase-fresh"
echo "now=$(date -Is) EE_NOW=$EE_NOW BRANCH=$BRANCH"
echo "exo_before=$(git ls-remote origin exo)"
echo "branch_remote_before=$(git ls-remote origin $BRANCH)"
git checkout -b "$BRANCH" 2>&1; echo "checkout_exit=$?"
git add builds/demo146 2>&1; echo "add_exit=$?"
echo "staged_files=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo146=$(git diff --cached --name-only | grep -vc '^builds/demo146/')"
echo "staged_snapshot_paths=$(git diff --cached --name-only | grep -c 'assets/[0-9]')"
git diff --cached --name-only | grep -v '^builds/demo146/assets' | head -20
git commit -m "demo146: F-GAME-98 license-key dialog rebased onto demo145-as-landed (consumer-ee1638 b32bf55, F-GAME-52 portal block present) - three-way merge-file per file (base demo143@257d7d9, other demo144@5235bb3): game3.js/page3.html/test3.mjs all clean rc=0; F98 pin block after F52 portal block at EOF anchor; unit 2311/0 (2296+15); NF_SHIP_EE:1630 inherited, not stamped" 2>&1; echo "commit_exit=$?"
COMMIT=$(git rev-parse HEAD)
echo "COMMIT=$COMMIT"
echo "commit_files=$(git show --name-only --format= $COMMIT | grep -c .) snapshot_in_commit=$(git show --name-only --format= $COMMIT | grep -c 'assets/[0-9]')"
git push origin "$BRANCH" 2>&1; echo "push_exit=$?"
echo "lsremote_branch=$(git ls-remote origin $BRANCH)"
echo "exo_after=$(git ls-remote origin exo)"
echo "wt_status_lines=$(git status --porcelain | wc -l)"
echo "index_sha_final=$(sha256sum builds/demo146/index.html)"
echo "=== PUSH DONE ==="
