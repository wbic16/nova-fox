#!/bin/bash
set +e
echo "=== COMMIT EE1576 demo111 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
git add builds/demo111; echo "add_exit=$?"
echo "staged_files=$(git diff --cached --name-only | wc -l)"
echo "non_demo111_staged=$(git diff --cached --name-only | grep -vc '^builds/demo111/')"
git commit -m "demo111: producer harness build EE1576 - console-close resume leg polls state.pos to >0.5 with 60s patience instead of fixed 900ms hold (EE1575 diagnosis of Jenkins #117)" 2>&1; echo "commit_exit=$?"
echo "new_head=$(git rev-parse HEAD)"
git log --oneline -3
git push origin exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "head_after=$(git rev-parse HEAD)"
echo "tracked_dirty_after=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== COMMIT DONE ==="
