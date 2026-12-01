#!/bin/bash
set +e
echo "=== PRODUCER EE1625 F-GAME-96 MERGE PHASE A (tree demo139; demo138 TAKEN by ee1624-mod-music-core) ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
EXO=$(git rev-parse origin/exo)
F94=$(git rev-parse origin/ee1624-fgame94-rebase)
F96=$(git rev-parse origin/ee1613-recoil-aggression)
echo "exo=$EXO f94=$F94 f96=$F96"
[ "$EXO" != "4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91" ] && { echo "STOP_HEAD_MOVED"; exit 3; }
[ "$F94" != "8ce1551a3af594bf19ff69341654297fe6e9f446" ] && { echo "STOP_F94_MOVED"; exit 3; }
[ "$F96" != "b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38" ] && { echo "STOP_F96_MOVED"; exit 3; }
BASE=e0d4a6702e30dc715cc02b3fa868ee9129982868
WT=~/nf-producer-ee1625-f96
if [ -e "$WT" ]; then echo "WT_EXISTS"; git worktree list | grep producer-ee1625; else
  git worktree add -b ee1625-fgame96-rebase "$WT" origin/ee1624-fgame94-rebase 2>&1; echo "wt_add_exit=$?"
fi
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
[ -d builds/demo139 ] && { echo "STOP_DEMO139_EXISTS_IN_WT"; exit 3; }
cp -a builds/demo137 builds/demo139
echo "copied demo137 -> demo139 files=$(find builds/demo139 -type f | wc -l)"
mkdir -p /tmp/ee1625
for f in world.js test3.mjs; do
  git show $BASE:builds/demo126/$f > /tmp/ee1625/base-$f
  git show $F96:builds/demo130/$f > /tmp/ee1625/other-$f
  cp builds/demo139/$f /tmp/ee1625/current-$f
  echo "--- $f hashes base/other/current ---"
  sha256sum /tmp/ee1625/base-$f /tmp/ee1625/other-$f /tmp/ee1625/current-$f
  echo "sizes base=$(wc -c < /tmp/ee1625/base-$f) other=$(wc -c < /tmp/ee1625/other-$f) current=$(wc -c < /tmp/ee1625/current-$f)"
done
# sanity: game3.js must be identical base vs other (F96 untouched)
git show $BASE:builds/demo126/game3.js | sha256sum
git show $F96:builds/demo130/game3.js | sha256sum
for f in world.js test3.mjs; do
  cp builds/demo139/$f /tmp/ee1625/merged-$f
  git merge-file /tmp/ee1625/merged-$f /tmp/ee1625/base-$f /tmp/ee1625/other-$f; rc=$?
  echo "MERGE $f rc=$rc conflicts=$(grep -c '^<<<<<<<' /tmp/ee1625/merged-$f)"
  grep -n '^<<<<<<<\|^=======\|^>>>>>>>' /tmp/ee1625/merged-$f | head -20
done
echo "--- world conflict hunks ---"
grep -n -B 8 -A 30 '^<<<<<<<' /tmp/ee1625/merged-world.js | head -250
echo "--- test3 conflict hunks heads ---"
grep -n -B 3 -A 10 '^<<<<<<<' /tmp/ee1625/merged-test3.mjs | head -150
echo "=== PHASE A DONE (merged files in /tmp/ee1625, NOT yet applied) ==="
