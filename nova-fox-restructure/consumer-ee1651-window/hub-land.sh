#!/bin/bash
set +e
echo "=== CONSUMER EE1651 LAND (F-GAME-105 dance onto demo153) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
find ~/nf-ship-ee1648 -maxdepth 2 -name "copy-tree.sh" 2>/dev/null; find ~/nf-repo -maxdepth 2 -name "copy-tree.sh" 2>/dev/null; ls ~/nf-ship-ee1648/*.sh 2>/dev/null | head
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
if [ -d ~/nf-consumer-ee1651 ]; then git worktree remove --force ~/nf-consumer-ee1651 2>&1; git branch -D consumer-ee1651 2>&1; fi
git worktree add -b consumer-ee1651 ~/nf-consumer-ee1651 origin/exo 2>&1; echo "wt_exit=$?"
cd ~/nf-consumer-ee1651 || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
ls *.sh 2>/dev/null | head; ls builds/demo148/copy-tree.sh 2>/dev/null; find . -maxdepth 2 -name "copy-tree.sh" | head -3
./copy-tree.sh builds/demo148 builds/demo153 2>&1 | tail -5; echo "copy_exit=$?"
ls builds/demo153/ | head -8
echo "demo153_snapshot_dirs:"; ls builds/demo153/assets/ | head
echo "demo153_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo153/game3.js | sort | uniq -c
mkdir -p /tmp/c1651
# delta sources: base demo141 @ a55d61d (archive), other demo144 @ 746913f (archive) — read via greeter repo objects
GR=~/nf-greeter-repo
for f in game3.js test3.mjs; do
  git -C $GR show a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4:builds/demo141/$f > /tmp/c1651/f105-base-$f; echo "f105-base-$f bytes=$(wc -c < /tmp/c1651/f105-base-$f)"
  git -C $GR show 746913ff777d480aeef955854db741edd2a433c2:builds/demo144/$f > /tmp/c1651/f105-other-$f; echo "f105-other-$f bytes=$(wc -c < /tmp/c1651/f105-other-$f)"
  echo "F105 $f base_vs_other_diff_lines=$(diff /tmp/c1651/f105-base-$f /tmp/c1651/f105-other-$f | wc -l) cur_vs_base_diff_lines=$(diff builds/demo153/$f /tmp/c1651/f105-base-$f | wc -l)"
done
# three-way merge with whole rollback
mkdir -p /tmp/c1651/backup-f105
for f in game3.js test3.mjs; do cp builds/demo153/$f /tmp/c1651/backup-f105/$f; done
FAIL=0
for f in game3.js test3.mjs; do
  git merge-file -p --diff3 builds/demo153/$f /tmp/c1651/f105-base-$f /tmp/c1651/f105-other-$f > /tmp/c1651/merged-f105-$f 2>/tmp/c1651/mergeerr-f105-$f
  RC=$?
  MARK=$(grep -c '^<<<<<<<' /tmp/c1651/merged-f105-$f)
  echo "F105 $f merge_rc=$RC conflict_markers=$MARK"
  if [ $RC -ne 0 ] || [ "$MARK" != "0" ]; then FAIL=1; cp /tmp/c1651/merged-f105-$f /tmp/c1651/conflict-f105-$f; fi
done
if [ $FAIL -eq 1 ]; then
  for f in game3.js test3.mjs; do cp /tmp/c1651/backup-f105/$f builds/demo153/$f; done
  echo "FEATURE[F105]=REBASE_NEEDED (rolled back whole)"
else
  for f in game3.js test3.mjs; do cp /tmp/c1651/merged-f105-$f builds/demo153/$f; done
  echo "FEATURE[F105]=CLEAN"
fi
echo "--- dance pins in landed tree ---"
grep -c "dance" builds/demo153/game3.js; grep -n "BIND.dance\|DANCE_MS\|mpDance\|tryDance" builds/demo153/game3.js | head -10
grep -c "F-GAME-105\|f105" builds/demo153/test3.mjs
echo "--- syntax checks ---"
cp builds/demo153/game3.js /tmp/c1651/game3-check.mjs; node --check /tmp/c1651/game3-check.mjs; echo "game3_check=$?"
node --check builds/demo153/test3.mjs; echo "test3_check=$?"
echo "=== LAND DONE ==="
