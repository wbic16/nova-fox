#!/bin/bash
set -u
cd ~/nf-repo || exit 1
echo "=== branches ==="
git branch -v | grep -E "a2-|demo|exo" | head -n 100
echo "=== skysso log ==="
git log --oneline -5 a2-skysso
git log --oneline -5 a2-monster
echo "=== 74bc378 ==="
git show --stat --oneline 74bc378 | head -n 100
echo "=== 74bc378 parent ==="
git rev-parse 74bc378^
git log --oneline -3 74bc378^
echo "=== 546f288 ==="
git show --stat --oneline 546f288 | head -n 100
echo "=== worktree status ==="
git -C ~/nf-a2-skysso status --porcelain
git -C ~/nf-a2-skysso rev-parse HEAD
echo "=== diff 74bc378 vs parent file names ==="
git diff --name-status 74bc378^ 74bc378 | head -n 200
echo "=== ls demo69 in 74bc378 ==="
git ls-tree -r --name-only 74bc378 -- builds/demo69 | head -n 100
echo "=== ls demo68 in 6931bc2 ==="
git ls-tree -r --name-only 6931bc2 -- builds/demo68 | head -n 100
echo "=== ls demo69 in 6931bc2? ==="
git ls-tree -r --name-only 6931bc2 -- builds/demo69 | head
echo "=== count check monster/skysso ==="
git show a2-monster:builds/demo69/test3.mjs | grep -c "check(" || true
git show 74bc378:builds/demo69/test3.mjs | grep -c "check(" || true
git show 546f288:builds/demo69/test3.mjs | grep -c "check(" || true
