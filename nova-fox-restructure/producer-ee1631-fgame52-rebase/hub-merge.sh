#!/bin/bash
set +e
echo "=== PRODUCER EE1631 F-GAME-52 MERGE PHASE A (tree demo142) ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
EXO=$(git rev-parse origin/exo)
PORTAL=$(git rev-parse origin/ee1617-portal-arrival)
echo "exo=$EXO portal=$PORTAL"
[ "$EXO" != "a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4" ] && { echo "STOP_HEAD_MOVED"; exit 3; }
[ "$PORTAL" != "f1498fc04cf1c68bf68f040c6761a94162526ee4" ] && { echo "STOP_PORTAL_MOVED"; exit 3; }
BASE=e63b21e324195fe35b9f1d90caf21d25129c533e
WT=~/nf-producer-ee1631-f52
if [ -e "$WT" ]; then echo "WT_EXISTS"; git worktree list | grep producer-ee1631; else
  git worktree add -b ee1631-fgame52-rebase "$WT" origin/exo 2>&1; echo "wt_add_exit=$?"
fi
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
[ -d builds/demo142 ] && { echo "STOP_DEMO142_EXISTS_IN_WT"; exit 3; }
cp -a builds/demo141 builds/demo142
echo "copied demo141 -> demo142 files=$(find builds/demo142 -type f | wc -l)"
mkdir -p /tmp/ee1631
for f in world.js game3.js test3.mjs; do
  git show $BASE:builds/demo131/$f > /tmp/ee1631/base-$f
  git show $PORTAL:builds/demo133/$f > /tmp/ee1631/other-$f
  cp builds/demo142/$f /tmp/ee1631/current-$f
  echo "--- $f hashes base/other/current ---"
  sha256sum /tmp/ee1631/base-$f /tmp/ee1631/other-$f /tmp/ee1631/current-$f
  echo "sizes base=$(wc -c < /tmp/ee1631/base-$f) other=$(wc -c < /tmp/ee1631/other-$f) current=$(wc -c < /tmp/ee1631/current-$f)"
  echo "diff base->other changed=$(diff /tmp/ee1631/base-$f /tmp/ee1631/other-$f | grep -c '^[<>]') base->current changed=$(diff /tmp/ee1631/base-$f /tmp/ee1631/current-$f | grep -c '^[<>]')"
done
for f in world.js game3.js test3.mjs; do
  cp builds/demo142/$f /tmp/ee1631/merged-$f
  git merge-file /tmp/ee1631/merged-$f /tmp/ee1631/base-$f /tmp/ee1631/other-$f; rc=$?
  echo "MERGE $f rc=$rc conflicts=$(grep -c '^<<<<<<<' /tmp/ee1631/merged-$f)"
  grep -n '^<<<<<<<\|^=======\|^>>>>>>>' /tmp/ee1631/merged-$f | head -30
done
echo "=== PHASE A DONE (merged files in /tmp/ee1631, NOT yet applied) ==="
