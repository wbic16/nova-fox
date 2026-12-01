#!/bin/bash
set +e
echo "=== RECON EE1567 demo109 START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "expected_head=87bcf8275385f71609d669d6e7daf1b74868cdaf"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "REBASE $f: $c"; TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "--- demo109 absence checks ---"
echo "demo109_on_exo_ls_tree:"; git ls-tree --name-only HEAD builds/ | grep -x 'builds/demo109' || echo "demo109 NOT on exo HEAD"
echo "demo109_dir_exists:"; ls -d builds/demo109 2>&1
echo "demo109_in_worktrees:"; git worktree list; for w in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do echo "worktree $w:"; ls -d "$w/builds/demo109" 2>&1; done
echo "demo109_remote_branches_grep:"; git ls-remote origin | grep -i demo109 || echo "no demo109 in ls-remote lines"
echo "branches_containing_demo109_path:"; for b in $(git branch -r | sed 's/^ *//'); do git ls-tree --name-only "$b" builds/ 2>/dev/null | grep -qx 'builds/demo109' && echo "FOUND demo109 on $b"; done; echo "branch_scan_done"
echo "all_remote_branches:"; git ls-remote origin
echo "--- demo108 checks ---"
echo "demo108_index_sha=$(sha256sum builds/demo108/index.html)"
echo "demo108_bytes=$(stat -c %s builds/demo108/index.html)"
echo "expected_demo108_sha=4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213"
echo "NF_SHIP demo108:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo108/index.html | sort | uniq -c
echo "highest trees:"; git ls-tree --name-only HEAD builds/ | tail -20
echo "=== RECON DONE ==="
