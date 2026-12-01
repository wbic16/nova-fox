#!/bin/bash
set -e
echo "=== COMMIT+PUSH EE1595 START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-harness-ee1595
echo "branch=$(git branch --show-current)"
git add builds/demo123
echo "staged_files=$(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo123/' && echo "STOP_OUTSIDE_DEMO123" && exit 2 || true
git diff --cached --stat | tail -3
git commit -m "demo123: producer harness EE1595 - update stale clean-UI e2e expectation to D1-ruled behaviour (quest+score render by default, sync remains gated); harness-only copy of demo120, unit 2058/0"
echo "commit=$(git rev-parse HEAD)"
git push origin ee1595-harness-d1-fix 2>&1; echo "push_exit=$?"
echo "lsremote_branch=$(git ls-remote origin ee1595-harness-d1-fix)"
echo "local_head=$(git rev-parse HEAD)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -5
echo "=== COMMIT DONE ==="
