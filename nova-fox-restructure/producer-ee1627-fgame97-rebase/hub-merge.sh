#!/bin/bash
set +e
echo "=== PRODUCER EE1627 F-GAME-97 MERGE PHASE A (tree demo140) ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
EXO=$(git rev-parse origin/exo)
F96=$(git rev-parse origin/ee1626-fgame96-rebase)
F97=$(git rev-parse origin/ee1616-threat-presentation)
echo "exo=$EXO f96=$F96 f97=$F97"
[ "$EXO" != "4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91" ] && { echo "STOP_HEAD_MOVED"; exit 3; }
[ "$F96" != "531f79a47bb013a5ba2b96f78ddbd9d172c8e8a3" ] && { echo "STOP_F96_MOVED"; exit 3; }
[ "$F97" != "09064dc7f2956cd953472d1856a60c7773873c50" ] && { echo "STOP_F97_MOVED"; exit 3; }
BASE=e63b21e324195fe35b9f1d90caf21d25129c533e
WT=~/nf-producer-ee1627-f97
if [ -e "$WT" ]; then echo "WT_EXISTS"; git worktree list | grep producer-ee1627; else
  git worktree add -b ee1627-fgame97-rebase "$WT" origin/ee1626-fgame96-rebase 2>&1; echo "wt_add_exit=$?"
fi
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
[ -d builds/demo140 ] && { echo "STOP_DEMO140_EXISTS_IN_WT"; exit 3; }
cp -a builds/demo139 builds/demo140
echo "copied demo139 -> demo140 files=$(find builds/demo140 -type f | wc -l)"
mkdir -p /tmp/ee1627
for f in world.js game3.js test3.mjs; do
  git show $BASE:builds/demo131/$f > /tmp/ee1627/base-$f
  git show $F97:builds/demo132/$f > /tmp/ee1627/other-$f
  cp builds/demo140/$f /tmp/ee1627/current-$f
  echo "--- $f hashes base/other/current ---"
  sha256sum /tmp/ee1627/base-$f /tmp/ee1627/other-$f /tmp/ee1627/current-$f
  echo "sizes base=$(wc -c < /tmp/ee1627/base-$f) other=$(wc -c < /tmp/ee1627/other-$f) current=$(wc -c < /tmp/ee1627/current-$f)"
  echo "diff base->other changed=$(diff /tmp/ee1627/base-$f /tmp/ee1627/other-$f | grep -c '^[<>]') base->current changed=$(diff /tmp/ee1627/base-$f /tmp/ee1627/current-$f | grep -c '^[<>]')"
done
for f in world.js game3.js test3.mjs; do
  cp builds/demo140/$f /tmp/ee1627/merged-$f
  git merge-file /tmp/ee1627/merged-$f /tmp/ee1627/base-$f /tmp/ee1627/other-$f; rc=$?
  echo "MERGE $f rc=$rc conflicts=$(grep -c '^<<<<<<<' /tmp/ee1627/merged-$f)"
  grep -n '^<<<<<<<\|^=======\|^>>>>>>>' /tmp/ee1627/merged-$f | head -30
done
echo "=== PHASE A DONE (merged files in /tmp/ee1627, NOT yet applied) ==="
