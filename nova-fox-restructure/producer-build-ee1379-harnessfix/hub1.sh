#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -5
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "BRANCH=$(git branch --show-current)"
git status --porcelain | head -20
echo "--- worktrees ---"
git worktree list
ls -d ~/nf-* 2>/dev/null
echo "--- crossHomeToNova ---"
grep -n "crossHomeToNova" builds/demo73/cdp_test3.mjs | head
L=$(grep -n "crossHomeToNova" builds/demo73/cdp_test3.mjs | head -1 | cut -d: -f1); echo first=$L
sed -n '140,230p' builds/demo73/cdp_test3.mjs
