#!/bin/bash
set -u
C=e3e9c39227dff607d647d8ead59eddb3ef031f08
cd ~/nf-repo || { echo NO_NF_REPO; exit 1; }
echo "=== ls-remote / origin/exo ==="
git ls-remote origin exo 2>&1
git fetch origin exo 2>&1 | tail -2
git rev-parse origin/exo 2>&1
echo "EXPECTED=$C"
echo "=== demo179 free? ==="
ls builds/ | tail -5
find ~ -maxdepth 4 -type d -name demo179 2>/dev/null | head
git ls-tree --name-only $C builds/ | tail -5
echo "=== worktrees / branches ee1797 ==="
git worktree list
git branch -a | grep -i 1797 || echo "no ee1797 branch"
ls -d ~/nf-build-ee1797 2>/dev/null || echo "no nf-build-ee1797 dir"
echo "=== copy-tree availability ==="
ls ~/nf-ship-ee1779/copy-tree.sh 2>/dev/null && echo HAS_COPY_TREE_1779
find ~ -maxdepth 2 -name "copy-tree.sh" 2>/dev/null
echo "=== demo178 identity at stamp ==="
for f in index.html lite.html world.js game3.js test3.mjs build3.py page3.html; do git show $C:builds/demo178/$f 2>/dev/null | sha256sum | sed "s|-|$f|"; done
git show $C:builds/demo178/game3.js | grep -c "NF_SHIP_EE:1792"
git show $C:builds/demo178/test3.mjs | grep -c 'check("smallone:' || true
git show $C:builds/demo178/test3.mjs | grep -c 'check("bouncer:'
echo "=== REBASE-NEEDED ==="
total=0; for f in *.md; do c=$(grep -c "REBASE-NEEDED" "$f" 2>/dev/null || true); echo "$f $c"; total=$((total+c)); done; echo "TOTAL=$total"
