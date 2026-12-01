#!/bin/bash
set -u
C=4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c
cd ~/nf-repo || { echo NO_NF_REPO; exit 1; }
echo "=== ls-remote / origin/exo ==="
git ls-remote origin exo 2>&1
git rev-parse origin/exo 2>&1
git fetch origin exo 2>&1 | tail -2
git rev-parse origin/exo 2>&1
echo "EXPECTED=$C"
echo "=== demo177 free? ==="
ls builds/ | tail -5
find ~ -maxdepth 4 -type d -name demo177 2>/dev/null | head
git ls-tree --name-only $C builds/ | tail -5
echo "=== worktrees / branches ee1783 ==="
git worktree list
git branch -a | grep -i 1783 || echo "no ee1783 branch"
ls -d ~/nf-build-ee1783 2>/dev/null || echo "no nf-build-ee1783 dir"
ls ~/nf-ship-ee1779/ 2>/dev/null | head
ls ~/nf-ship-ee1779/copy-tree.sh 2>/dev/null && echo HAS_COPY_TREE_1779
ls ~/nf-consumer-ee1778/copy-tree.sh 2>/dev/null && echo HAS_COPY_TREE_CONSUMER
echo "=== demo176 identity at stamp ==="
for f in index.html lite.html world.js game3.js test3.mjs build3.py page3.html; do git show $C:builds/demo176/$f 2>/dev/null | sha256sum | sed "s|-|$f|"; done
git show $C:builds/demo176/game3.js | grep -c "NF_SHIP_EE:1779"
git show $C:builds/demo176/test3.mjs | grep -c "check("
echo "=== REBASE-NEEDED ==="
total=0; for f in *.md; do c=$(grep -c "REBASE-NEEDED" "$f" 2>/dev/null || true); total=$((total+c)); done; echo "TOTAL=$total"
