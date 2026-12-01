#!/bin/bash
set +e
echo "=== COMMIT EE1571 demo110 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
git add builds/demo110; echo "add_exit=$?"
echo "staged_files=$(git diff --cached --name-only | wc -l)"
echo "non_demo110_staged=$(git diff --cached --name-only | grep -vc '^builds/demo110/')"
git commit -m "demo110: producer harness build EE1571 - slope-probe entry hp pin to full before foxSnapBefore (EE1570 diagnosis of Jenkins #116)" 2>&1; echo "commit_exit=$?"
echo "new_head=$(git rev-parse HEAD)"
git log --oneline -3
git push origin exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "head_after=$(git rev-parse HEAD)"
echo "tracked_dirty_after=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== COMMIT DONE ==="
