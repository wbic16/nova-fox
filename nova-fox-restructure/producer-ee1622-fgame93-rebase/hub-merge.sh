#!/bin/bash
set +e
echo "=== PRODUCER EE1622 F-GAME-93 MERGE PHASE A ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
EXO=$(git rev-parse origin/exo)
echo "exo=$EXO"
[ "$EXO" != "4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91" ] && { echo "STOP_HEAD_MOVED"; exit 3; }
BASE=e0d4a6702e30dc715cc02b3fa868ee9129982868
F93=af5036848044f4e1de2eb90784b7689cd59397eb
WT=~/nf-producer-ee1622-f93
if [ -e "$WT" ]; then echo "WT_EXISTS"; git worktree list | grep producer-ee1622; else
  git worktree add -b ee1622-fgame93-rebase "$WT" origin/exo 2>&1; echo "wt_add_exit=$?"
fi
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
[ -d builds/demo136 ] && { echo "STOP_DEMO136_EXISTS_IN_WT"; exit 3; }
cp -a builds/demo135 builds/demo136
echo "copied demo135 -> demo136 files=$(find builds/demo136 -type f | wc -l)"
mkdir -p /tmp/ee1622
for f in game3.js page3.html test3.mjs; do
  git show $BASE:builds/demo126/$f > /tmp/ee1622/base-$f
  git show $F93:builds/demo129/$f > /tmp/ee1622/other-$f
  cp builds/demo136/$f /tmp/ee1622/current-$f
  echo "--- $f hashes base/other/current ---"
  sha256sum /tmp/ee1622/base-$f /tmp/ee1622/other-$f /tmp/ee1622/current-$f
done
for f in game3.js page3.html; do
  git merge-file builds/demo136/$f /tmp/ee1622/base-$f /tmp/ee1622/other-$f; rc=$?
  echo "MERGE $f rc=$rc conflicts=$(grep -c '^<<<<<<<' builds/demo136/$f)"
done
node --check builds/demo136/game3.js; echo "check_game3=$?"
cp builds/demo136/test3.mjs /tmp/ee1622/test3-merged.mjs
git merge-file /tmp/ee1622/test3-merged.mjs /tmp/ee1622/base-test3.mjs /tmp/ee1622/other-test3.mjs; echo "MERGE test3 rc=$?"
echo "conflict_markers=$(grep -c '^<<<<<<<' /tmp/ee1622/test3-merged.mjs)"
grep -n '^<<<<<<<\|^=======\|^>>>>>>>' /tmp/ee1622/test3-merged.mjs
echo "--- conflict hunk with context ---"
grep -n -B 15 -A 80 '^<<<<<<<' /tmp/ee1622/test3-merged.mjs | head -160
echo "=== PHASE A DONE (test3 NOT yet applied to tree) ==="
