#!/bin/bash
set +e
echo "=== PRODUCER FIX EE1357 DIAG START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
echo "branch=$(git branch --show-current)"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_after=$(git rev-parse origin/exo 2>&1)"
echo "head_after_fetch=$(git rev-parse HEAD)"
echo "--- worktrees ---"
git worktree list 2>&1
echo "--- build3.py lines 340-445 ---"
sed -n '340,445p' builds/demo73/build3.py | cat -n
echo "--- parts / PART_NAMES grep ---"
grep -n "PART_NAMES\|parts\s*=\|collectibles\|xfactor" builds/demo73/build3.py | head -60
echo "=== DIAG DONE ==="
