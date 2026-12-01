#!/bin/bash
set +e
echo "=== CHECKSTATE after interrupted mergecommit ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "--- consumer worktree ---"
git -C ~/nf-consumer-ee1600 log --oneline -3 2>&1
echo "consumer_head=$(git -C ~/nf-consumer-ee1600 rev-parse HEAD 2>&1)"
echo "consumer_status_count=$(git -C ~/nf-consumer-ee1600 status --porcelain 2>/dev/null | wc -l)"
git -C ~/nf-consumer-ee1600 status --porcelain 2>/dev/null | head -5
echo "demo126_in_nf_repo=$(ls -d ~/nf-repo/builds/demo126 2>/dev/null || echo ABSENT)"
echo "=== CHECKSTATE DONE ==="
