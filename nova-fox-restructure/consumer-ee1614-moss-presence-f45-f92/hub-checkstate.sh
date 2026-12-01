#!/bin/bash
set +e
echo "=== CHECKSTATE after land push / nf-repo divergence ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
echo "nf_repo_branch=$(git branch --show-current)"
echo "nf_repo_head=$(git rev-parse HEAD)"
git log --oneline -3
echo "nf_repo_head_parent=$(git rev-parse HEAD^)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "nf_repo_head_on_origin? $(git branch -r --contains HEAD 2>/dev/null | head -3)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -8
echo "demo131_in_nf_repo=$(ls -d ~/nf-repo/builds/demo131 2>/dev/null || echo ABSENT)"
echo "--- consumer worktree ---"
echo "consumer_head=$(git -C ~/nf-consumer-ee1614 rev-parse HEAD)"
echo "consumer_status=$(git -C ~/nf-consumer-ee1614 status --porcelain | wc -l)"
echo "consumer_demo131_index=$(sha256sum ~/nf-consumer-ee1614/builds/demo131/index.html)"
echo "=== CHECKSTATE DONE ==="
