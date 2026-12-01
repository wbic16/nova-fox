#!/bin/bash
set +e
echo "=== RECON EE1571 demo110 START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "expected_head=e5c75c2c74b419b3a4688e62c2635675e258c22a"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
echo "--- demo110 absence checks ---"
git ls-tree --name-only HEAD builds/ | grep -x 'builds/demo110' || echo "demo110 NOT on exo HEAD"
ls -d builds/demo110 2>&1
git worktree list; for w in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do echo "worktree $w:"; ls -d "$w/builds/demo110" 2>&1; done
git ls-remote origin | grep -i demo110 || echo "no demo110 in ls-remote lines"
for b in $(git branch -r | sed 's/^ *//'); do git ls-tree --name-only "$b" builds/ 2>/dev/null | grep -qx 'builds/demo110' && echo "FOUND demo110 on $b"; done; echo "branch_scan_done"
echo "highest trees:"; git ls-tree --name-only HEAD builds/ | tail -20
echo "demo109_index_sha=$(sha256sum builds/demo109/index.html 2>&1)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo109/index.html | sort | uniq -c
echo "=== RECON DONE ==="
