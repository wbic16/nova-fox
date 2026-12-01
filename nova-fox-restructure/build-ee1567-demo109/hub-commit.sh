#!/bin/bash
set +e
echo "=== COMMIT EE1567 demo109 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
git add builds/demo109; echo "add_exit=$?"
git status --porcelain | head -10
echo "staged_files=$(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo109/' | head; echo "non_demo109_staged=$(git diff --cached --name-only | grep -vc '^builds/demo109/')"
git commit -m "demo109: producer harness build EE1567 - narration 28 beats (BEAT-dance), slope foxSnapBefore entry-hp snapshot (EE1566 diagnosis of Jenkins #115)" 2>&1; echo "commit_exit=$?"
echo "new_head=$(git rev-parse HEAD)"
git log --oneline -3
git push origin exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "head_after=$(git rev-parse HEAD)"
echo "tracked_dirty_after=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -10
echo "=== COMMIT DONE ==="
