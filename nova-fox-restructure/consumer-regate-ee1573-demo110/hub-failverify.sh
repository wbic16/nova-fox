#!/bin/bash
set +e
echo "=== CONSUMER REGATE EE1573 FAIL-VERIFY (no stamp, no stage) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo110_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo110/index.html | sort | uniq -c
echo "ship_worktrees:"; git worktree list
ls -d ~/nf-ship-ee* 2>/dev/null; echo "ship_dir_list_done"
echo "--- awsbox staging + webroot AFTER (must equal recon BEFORE) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/ | tail -4; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -4' 2>&1 | grep -v cargo; echo "aws_exit=$?"
echo "=== FAIL-VERIFY DONE ==="
