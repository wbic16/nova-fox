#!/bin/bash
set +e
echo "=== PRODUCER EE1642 DOOR-HARNESS-FIX RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2; echo "fetch_exit=$?"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=c443d5c6ed614e9a3d58d726ed7b4a103bd88669"
echo "--- worktrees ---"
git worktree list
echo "consumer_head=$(git -C ~/nf-consumer-ee1638 rev-parse HEAD 2>&1) EXPECTED=b32bf55519a54cf2659deba2ceb0e02f745e6f13"
echo "consumer_status_lines=$(git -C ~/nf-consumer-ee1638 status --porcelain 2>/dev/null | wc -l)"
echo "producer_head=$(git -C ~/nf-producer-ee1640-f98fresh rev-parse HEAD 2>&1) EXPECTED=1b6b167f938a6abf44723456de87b257dc2bcaf7"
echo "producer_branch=$(git -C ~/nf-producer-ee1640-f98fresh branch --show-current 2>&1) EXPECTED=ee1641-fgame98-rebase-fresh"
echo "producer_status_lines=$(git -C ~/nf-producer-ee1640-f98fresh status --porcelain 2>/dev/null | wc -l)"
P=~/nf-producer-ee1640-f98fresh/builds/demo146
echo "demo146_index_sha=$(sha256sum $P/index.html) EXPECTED=671ebc1800b30882a150d9fb3be24fdf726cbac70159889057369c7cf3559821"
echo "demo146_cdp_sha=$(sha256sum $P/cdp_test3.mjs) EXPECTED=ea1fa551581bb6a1b6ad9aba45c29c3c927e87a4f549bc3ac37bf556dbfcbb47"
echo "demo146_NF=$(grep -o 'NF_SHIP_EE:[0-9]*' $P/index.html | sort | uniq -c)"
echo "demo145_cdp_sha=$(sha256sum ~/nf-consumer-ee1638/builds/demo145/cdp_test3.mjs)"
echo "demo126_cdp_sha=$(sha256sum ~/nf-repo/builds/demo126/cdp_test3.mjs 2>/dev/null)"
echo "--- demo147 FREE CHECK ---"
TAKEN=0
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo147" ] && { echo "demo147 ON DISK $wt"; TAKEN=1; }; done
[ -d ~/nf-repo/builds/demo147 ] && { echo "demo147 IN nf-repo/builds"; TAKEN=1; }
git ls-tree --name-only origin/exo builds/ | grep -qx 'builds/demo147' && { echo "demo147 ON origin/exo"; TAKEN=1; }
for ref in $(git for-each-ref --format='%(refname)' refs/heads/); do git ls-tree --name-only $ref builds/ 2>/dev/null | grep -qx 'builds/demo147' && { echo "demo147 ON LOCAL BRANCH $ref"; TAKEN=1; }; done
for b in $(git ls-remote origin 'refs/heads/*' | awk '{print $1}'); do git ls-tree --name-only $b builds/ 2>/dev/null | grep -qx 'builds/demo147' && { echo "demo147 ON REMOTE REF $b"; TAKEN=1; }; done
echo "demo147_taken=$TAKEN"
echo "highest_demo_on_exo:"; git ls-tree --name-only origin/exo builds/ | tail -5
echo "highest_demo_in_producer_wt:"; ls ~/nf-producer-ee1640-f98fresh/builds/ | tail -5
echo "wt_exists_ee1642=$([ -d ~/nf-producer-ee1642-doorfix ] && echo YES || echo NO)"
echo "copy_tree_usage:"; head -30 ~/nf-producer-ee1640-f98fresh/copy-tree.sh 2>/dev/null || head -30 ~/nf-repo/copy-tree.sh
echo "--- cdp_test3.mjs structure (demo146) ---"
wc -l $P/cdp_test3.mjs
grep -n "THE DOOR STANDS\|faceTheRing\|walkThroughRift\|portalState\|crossHomeSnap\|check(\|section\|^// ===" $P/cdp_test3.mjs | head -80
echo "=== RECON DONE ==="
