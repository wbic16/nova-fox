#!/bin/bash
set -u
cd /home/wbic16/nf-repo || { echo NF_REPO_MISSING; exit 1; }
echo "=== worktrees ==="
git worktree list
echo "=== tips ==="
for b in a2-skysso a2-monster a2-grav a2-portal a2-load a2-move exo; do echo "$b $(git rev-parse $b 2>&1) $(git log -1 --format=%s $b 2>&1)"; done
echo "=== skysso chain ==="
git log --oneline -4 a2-skysso
echo "=== monster chain ==="
git log --oneline -6 a2-monster
echo "=== ancestor check monster->skysso (expect FAIL=1 if transplant) ==="
git merge-base --is-ancestor a2-monster a2-skysso; echo "exit=$?"
git merge-base a2-monster a2-skysso
echo "=== skysso tip parents ==="
git log -2 --format='%H parents:%P %s' a2-skysso
ORIG=$(git rev-parse a2-skysso^)
echo "orig_candidate=$ORIG"
git log -1 --format='%H parents:%P %s' $ORIG
echo "parent of orig:"
git log -1 --format='%H %s' $ORIG^ 2>&1
echo "expected base 6931bc2:"
git rev-parse 6931bc2; git log -1 --format='%H %s' 6931bc2
[ "$(git rev-parse $ORIG^)" = "$(git rev-parse 6931bc2)" ] && echo BASE_MATCH_YES || echo BASE_MATCH_NO
echo "=== skysso worktree status ==="
if [ -d /home/wbic16/nf-a2-skysso ]; then cd /home/wbic16/nf-a2-skysso && git status --porcelain=v1 -b && git rev-parse HEAD; else echo WT_A2SKYSSO_MISSING; ls -d /home/wbic16/nf-a2-* 2>&1; fi
echo "=== consumer worktree status (read only) ==="
if [ -d /home/wbic16/nf-a2-consumer ]; then cd /home/wbic16/nf-a2-consumer && git status --porcelain=v1 -b | head -n 20 && git rev-parse HEAD; else echo WT_CONSUMER_MISSING; fi
echo "=== skysso delta vs base ==="
cd /home/wbic16/nf-repo
git diff --stat 6931bc2 $ORIG | tail -20
git diff --name-status 6931bc2 $ORIG
echo "=== check counts ==="
echo "monster test3 check(): $(git show a2-monster:builds/demo69/test3.mjs | grep -c 'check(')"
echo "skysso-orig test3 check(): $(git show $ORIG:builds/demo69/test3.mjs | grep -c 'check(')"
echo "skysso-tip test3 check(): $(git show a2-skysso:builds/demo69/test3.mjs | grep -c 'check(')"
echo DONE
