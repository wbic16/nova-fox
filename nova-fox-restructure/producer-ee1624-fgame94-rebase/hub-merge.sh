#!/bin/bash
set +e
echo "=== PRODUCER EE1624 F-GAME-94 MERGE PHASE A ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
EXO=$(git rev-parse origin/exo)
F93=$(git rev-parse origin/ee1622-fgame93-rebase)
echo "exo=$EXO f93=$F93"
[ "$EXO" != "4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91" ] && { echo "STOP_HEAD_MOVED"; exit 3; }
[ "$F93" != "553786b36f81a1371db02cadbda2cbfeec25cd1b" ] && { echo "STOP_F93_MOVED"; exit 3; }
BASE=e0d4a6702e30dc715cc02b3fa868ee9129982868
F94=7950bdad62e8f11b6ce0291c5b4a42d645f54f30
WT=~/nf-producer-ee1624-f94
if [ -e "$WT" ]; then echo "WT_EXISTS"; git worktree list | grep producer-ee1624; else
  git worktree add -b ee1624-fgame94-rebase "$WT" origin/ee1622-fgame93-rebase 2>&1; echo "wt_add_exit=$?"
fi
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
[ -d builds/demo137 ] && { echo "STOP_DEMO137_EXISTS_IN_WT"; exit 3; }
cp -a builds/demo136 builds/demo137
echo "copied demo136 -> demo137 files=$(find builds/demo137 -type f | wc -l)"
mkdir -p /tmp/ee1624
for f in world.js game3.js page3.html test3.mjs; do
  git show $BASE:builds/demo126/$f > /tmp/ee1624/base-$f
  git show $F94:builds/demo128/$f > /tmp/ee1624/other-$f
  cp builds/demo137/$f /tmp/ee1624/current-$f
  echo "--- $f hashes base/other/current ---"
  sha256sum /tmp/ee1624/base-$f /tmp/ee1624/other-$f /tmp/ee1624/current-$f
  echo "sizes base=$(wc -c < /tmp/ee1624/base-$f) other=$(wc -c < /tmp/ee1624/other-$f) current=$(wc -c < /tmp/ee1624/current-$f)"
done
for f in world.js game3.js page3.html; do
  cp builds/demo137/$f /tmp/ee1624/merged-$f
  git merge-file /tmp/ee1624/merged-$f /tmp/ee1624/base-$f /tmp/ee1624/other-$f; rc=$?
  echo "MERGE $f rc=$rc conflicts=$(grep -c '^<<<<<<<' /tmp/ee1624/merged-$f)"
  grep -n '^<<<<<<<\|^=======\|^>>>>>>>' /tmp/ee1624/merged-$f | head -20
done
cp builds/demo137/test3.mjs /tmp/ee1624/merged-test3.mjs
git merge-file /tmp/ee1624/merged-test3.mjs /tmp/ee1624/base-test3.mjs /tmp/ee1624/other-test3.mjs; echo "MERGE test3 rc=$?"
echo "test3_conflict_markers=$(grep -c '^<<<<<<<' /tmp/ee1624/merged-test3.mjs)"
grep -n '^<<<<<<<\|^=======\|^>>>>>>>' /tmp/ee1624/merged-test3.mjs | head -20
echo "--- world conflict hunks ---"
grep -n -B 5 -A 40 '^<<<<<<<' /tmp/ee1624/merged-world.js | head -200
echo "--- test3 conflict hunks heads ---"
grep -n -B 3 -A 10 '^<<<<<<<' /tmp/ee1624/merged-test3.mjs | head -120
echo "=== PHASE A DONE (merged files in /tmp/ee1624, NOT yet applied) ==="
