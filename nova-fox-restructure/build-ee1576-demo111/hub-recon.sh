#!/bin/bash
set +e
echo "=== RECON EE1576 demo111 START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "expected_head=75a50f867b8ad130fa1296c87c2ed81366c877ce"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
echo "--- demo111 absence checks ---"
git ls-tree --name-only HEAD builds/ | grep -x 'builds/demo111' || echo "demo111 NOT on exo HEAD"
ls -d builds/demo111 2>&1
git worktree list; for w in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do echo "worktree $w:"; ls -d "$w/builds/demo111" 2>&1; done
git ls-remote origin | grep -i demo111 || echo "no demo111 in ls-remote lines"
for b in $(git branch -r | sed 's/^ *//'); do git ls-tree --name-only "$b" builds/ 2>/dev/null | grep -qx 'builds/demo111' && echo "FOUND demo111 on $b"; done; echo "branch_scan_done"
echo "highest trees:"; git ls-tree --name-only HEAD builds/ | tail -20
echo "demo110_index_sha=$(sha256sum builds/demo110/index.html 2>&1)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo110/index.html | sort | uniq -c
echo "=== RECON DONE ==="
