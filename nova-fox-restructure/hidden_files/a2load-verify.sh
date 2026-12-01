#!/bin/bash
cd ~/nf-repo || exit 1
echo "=== bc537c2 full log ==="
git log -1 --format='%H%n%an %ae%n%ad%n%s%n%b' bc537c2
echo "=== a2-load graph ==="
git log --oneline --graph -6 a2-load a2-move
echo "=== is a2-move ancestor of a2-load? ==="
git merge-base --is-ancestor a2-move a2-load && echo YES || echo NO
echo "=== merge-base a2-load a2-move ==="
git merge-base a2-load a2-move
echo "=== bc537c2 stat ==="
git show --stat bc537c2
echo "=== bc537c2 diff (first 250 lines) ==="
git show bc537c2 | head -n 250
echo "=== delta a2-load vs a2-move (names) ==="
git diff --stat a2-move..a2-load
echo "=== delta a2-load vs 6931bc2 (names) ==="
git diff --stat 6931bc2..a2-load
echo "=== worktree status a2-load ==="
git -C ~/nf-a2-load status --short --branch
echo "=== find test3.mjs in a2-load worktree ==="
find ~/nf-a2-load -name test3.mjs -not -path '*/node_modules/*' 2>/dev/null
find ~/nf-a2-load -maxdepth 2 -type d | head -n 30
