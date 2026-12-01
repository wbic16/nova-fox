#!/bin/bash
set -u
cd /home/wbic16/nf-repo || { echo NF_REPO_MISSING; exit 1; }
echo "=== worktrees ==="
git worktree list
echo "=== tips ==="
for b in a2-monster a2-grav a2-portal a2-load a2-move; do echo "$b $(git rev-parse $b 2>&1) $(git log -1 --format=%s $b 2>&1)"; done
echo "=== monster chain ==="
git log --oneline -6 a2-monster
echo "=== grav chain ==="
git log --oneline -6 a2-grav
echo "=== ancestor check grav->monster (expect FAIL=1) ==="
git merge-base --is-ancestor a2-grav a2-monster; echo "exit=$?"
git merge-base a2-grav a2-monster; echo "mergebase_exit=$?"
echo "=== monster tip parents ==="
git log -1 --format='%H parents:%P' a2-monster
echo "transplant parent (2nd commit):"
git log -2 --format='%H parents:%P %s' a2-monster
echo "=== original monster commit parent check ==="
# tip is transplant; its parent should be original MONSTER commit
ORIG=$(git rev-parse a2-monster^)
echo "orig_candidate=$ORIG"
git log -1 --format='%H parents:%P %s' $ORIG
echo "parent of orig:"
git log -1 --format='%H %s' $ORIG^ 2>&1
echo "expected base 6931bc2 full:"
git rev-parse 6931bc2 2>&1; git log -1 --format='%H %s' 6931bc2 2>&1
echo "is orig parent == 6931bc2?"
[ "$(git rev-parse $ORIG^)" = "$(git rev-parse 6931bc2)" ] && echo YES || echo NO
echo "=== grav tip full ==="
git log -1 --format='%H parents:%P %s' a2-grav
git rev-parse 46869e4
echo "=== worktree nf-a2-monster status ==="
cd /home/wbic16/nf-a2-monster || { echo WT_MISSING; exit 1; }
git status --porcelain=v1 -b
git rev-parse HEAD; git log -1 --format='%H %s' HEAD
echo "=== monster delta vs base (files) ==="
cd /home/wbic16/nf-repo
git diff --stat 6931bc2 $ORIG -- builds/demo69/ 2>&1 | tail -30
echo "--- name-status ---"
git diff --name-status 6931bc2 $ORIG 2>&1
echo "=== check counts ==="
echo "grav test3 check(): $(git show a2-grav:builds/demo69/test3.mjs | grep -c 'check(')"
echo "monster-orig test3 check(): $(git show $ORIG:builds/demo69/test3.mjs | grep -c 'check(')"
echo "monster-tip test3 check(): $(git show a2-monster:builds/demo69/test3.mjs | grep -c 'check(')"
echo "base test3 check(): $(git show 6931bc2:builds/demo69/test3.mjs 2>&1 | grep -c 'check(' || git show 6931bc2:builds/demo68/test3.mjs 2>&1 | grep -c 'check(')"
echo "=== demo paths in base ==="
git ls-tree --name-only 6931bc2 builds/ 2>&1 | head
git ls-tree --name-only $ORIG builds/ 2>&1 | head
echo DONE
