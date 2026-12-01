#!/bin/bash
set -u
cd ~/nf-wg9 || exit 1
echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git status
echo "=== diff stat ==="; git diff --stat
echo "=== diff numstat ==="; git diff --numstat
echo "=== diff ==="; git diff | head -n 600
echo "=== untracked ==="; git ls-files --others --exclude-standard
echo "=== log wg9 ==="; git log --oneline -3
echo "=== stash ==="; git stash list
ls -la builds/demo72/world.js builds/demo72/game3.js builds/demo72/test3.mjs
stat -c '%y %n' builds/demo72/world.js builds/demo72/game3.js builds/demo72/test3.mjs
echo "=== DONE ==="
