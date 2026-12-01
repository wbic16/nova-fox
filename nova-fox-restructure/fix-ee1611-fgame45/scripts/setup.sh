#!/bin/bash
set -e
cd ~/nf-repo
git fetch origin exo 2>&1 | tail -2
echo "HEAD $(git rev-parse origin/exo)"
ls builds/ | grep -E "demo12[7-9]|demo13" || echo "no demo127-13x in builds list"
git branch -a | grep -E "1611|demo129" || echo "no 1611 branch"
ls -d ~/nf-fgame45-ee1611 2>/dev/null || echo "worktree free"
git worktree list | grep -i 1611 || echo "no 1611 worktree"
# unit baseline in demo126
cd builds/demo126 && node test3.mjs 2>&1 | tail -3
