#!/bin/bash
set +e
echo "=== PRODUCER EE1617 MERGE PHASE A ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
EXO=$(git rev-parse origin/exo)
echo "exo=$EXO"
[ "$EXO" != "e63b21e324195fe35b9f1d90caf21d25129c533e" ] && { echo "STOP_HEAD_MOVED"; exit 3; }
MOSS=58215d2bea0c8df92a6dcf014c529081948ba3db
HUM=55480d04ba067d5fe6228c5c4108ce4c15ac4175
WT=~/nf-producer-ee1617-hum
if [ -e "$WT" ]; then echo "WT_EXISTS"; git worktree list | grep producer-ee1617; else
  git worktree add -b ee1617-hum-bound-rebase "$WT" origin/exo 2>&1; echo "wt_add_exit=$?"
fi
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
[ -d builds/demo134 ] && { echo "STOP_DEMO134_EXISTS_IN_WT"; exit 3; }
cp -a builds/demo131 builds/demo134
echo "copied demo131 -> demo134 files=$(find builds/demo134 -type f | wc -l)"
mkdir -p /tmp/ee1617
for f in world.js game3.js test3.mjs; do
  git show $MOSS:builds/demo127/$f > /tmp/ee1617/base-$f
  git show $HUM:builds/demo128/$f > /tmp/ee1617/other-$f
  cp builds/demo134/$f /tmp/ee1617/current-$f
  echo "--- $f hashes base/other/current ---"
  sha256sum /tmp/ee1617/base-$f /tmp/ee1617/other-$f /tmp/ee1617/current-$f
done
for f in world.js game3.js; do
  git merge-file builds/demo134/$f /tmp/ee1617/base-$f /tmp/ee1617/other-$f; rc=$?
  echo "MERGE $f rc=$rc conflicts=$(grep -c '^<<<<<<<' builds/demo134/$f)"
  node --check builds/demo134/$f; echo "check_$f=$?"
done
# test3 to temp first
cp builds/demo134/test3.mjs /tmp/ee1617/test3-merged.mjs
git merge-file /tmp/ee1617/test3-merged.mjs /tmp/ee1617/base-test3.mjs /tmp/ee1617/other-test3.mjs; echo "MERGE test3 rc=$?"
echo "conflict_markers=$(grep -c '^<<<<<<<' /tmp/ee1617/test3-merged.mjs)"
grep -n -A 12 '^<<<<<<<' /tmp/ee1617/test3-merged.mjs | head -60
echo "--- demo131 import line (current) ---"
grep -n "from \"./world.js\"" /tmp/ee1617/current-test3.mjs | head -3
grep -n "from \"./world.js\"" /tmp/ee1617/base-test3.mjs | head -3
grep -n "from \"./world.js\"" /tmp/ee1617/other-test3.mjs | head -3
echo "=== PHASE A DONE (test3 NOT yet applied to tree) ==="
