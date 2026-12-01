#!/bin/bash
set +e
cd ~/nf-repo || { echo NO_NF_REPO; exit 1; }
git fetch origin 2>&1 | tail -5
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "BRANCH=$(git branch --show-current)"
echo "STATUS:"; git status --porcelain | head -20
echo "--- worktrees ---"; git worktree list
echo "--- nf dirs ---"; ls -d ~/nf-* 2>/dev/null
echo "--- flicker ---"; cd ~/nf-flicker 2>/dev/null && { echo "FLICKER_HEAD=$(git rev-parse HEAD)"; echo "FLICKER_BRANCH=$(git branch --show-current)"; git status --porcelain | head; }
