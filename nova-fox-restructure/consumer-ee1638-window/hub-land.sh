#!/bin/bash
set +e
echo "=== CONSUMER EE1638 LAND START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "lsremote_exo_pre=$(git ls-remote origin exo)"
[ -d ~/nf-consumer-ee1638 ] && { echo "WT_EXISTS_ABORT"; exit 1; }
git worktree add -b consumer-ee1638 ~/nf-consumer-ee1638 c443d5c6ed614e9a3d58d726ed7b4a103bd88669 2>&1; echo "wt_exit=$?"
cd ~/nf-consumer-ee1638 || exit 1
echo "wt_head=$(git rev-parse HEAD) branch=$(git branch --show-current) status=$(git status --porcelain | wc -l)"
./copy-tree.sh builds/demo142 builds/demo145 2>&1; echo "copy_exit=$?"
ls builds/demo145 | head -5
echo "demo145_index_sha_pre=$(sha256sum builds/demo145/index.html)"
echo "demo145_snapshot_dirs=$(find builds/demo145/assets -maxdepth 1 -type d -regex '.*/[0-9]+' | wc -l)"
mkdir -p /tmp/c1638
# --- extract delta sources ---
git show consumer-ee1633:builds/demo143/game3.js > /tmp/c1638/f98-base-game3.js
git show consumer-ee1633:builds/demo143/page3.html > /tmp/c1638/f98-base-page3.html
git show consumer-ee1633:builds/demo143/test3.mjs > /tmp/c1638/f98-base-test3.mjs
git show ee1637-fgame98-rebase:builds/demo144/game3.js > /tmp/c1638/f98-other-game3.js
git show ee1637-fgame98-rebase:builds/demo144/page3.html > /tmp/c1638/f98-other-page3.html
git show ee1637-fgame98-rebase:builds/demo144/test3.mjs > /tmp/c1638/f98-other-test3.mjs
git show a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4:builds/demo141/world.js > /tmp/c1638/f52-base-world.js
git show a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4:builds/demo141/game3.js > /tmp/c1638/f52-base-game3.js
git show a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4:builds/demo141/test3.mjs > /tmp/c1638/f52-base-test3.mjs
git show ee1632-fgame52-rebase:builds/demo142/world.js > /tmp/c1638/f52-other-world.js
git show ee1632-fgame52-rebase:builds/demo142/game3.js > /tmp/c1638/f52-other-game3.js
git show ee1632-fgame52-rebase:builds/demo142/test3.mjs > /tmp/c1638/f52-other-test3.mjs
echo "--- delta sizes (base->other changed lines) ---"
for f in game3.js page3.html test3.mjs; do echo "F98 $f diff_lines=$(diff /tmp/c1638/f98-base-$f /tmp/c1638/f98-other-$f | wc -l)"; done
for f in world.js game3.js test3.mjs; do echo "F52 $f diff_lines=$(diff /tmp/c1638/f52-base-$f /tmp/c1638/f52-other-$f | wc -l)"; done
echo "--- current(demo145) vs bases ---"
for f in game3.js page3.html test3.mjs; do echo "cur_vs_f98base $f diff_lines=$(diff builds/demo145/$f /tmp/c1638/f98-base-$f | wc -l)"; done
for f in world.js game3.js test3.mjs; do echo "cur_vs_f52base $f diff_lines=$(diff builds/demo145/$f /tmp/c1638/f52-base-$f | wc -l)"; done

merge_feature() {
  FEAT=$1; BASEPFX=$2; shift 2; FILES="$@"
  echo "--- MERGE $FEAT files: $FILES ---"
  mkdir -p /tmp/c1638/backup-$FEAT
  for f in $FILES; do cp builds/demo145/$f /tmp/c1638/backup-$FEAT/$f; done
  FAIL=0
  for f in $FILES; do
    git merge-file -p --diff3 builds/demo145/$f /tmp/c1638/$BASEPFX-base-$f /tmp/c1638/$BASEPFX-other-$f > /tmp/c1638/merged-$BASEPFX-$f 2>/tmp/c1638/mergeerr-$BASEPFX-$f
    RC=$?
    MARK=$(grep -c '^<<<<<<<' /tmp/c1638/merged-$BASEPFX-$f)
    echo "$FEAT $f merge_rc=$RC conflict_markers=$MARK"
    if [ $RC -ne 0 ] || [ "$MARK" != "0" ]; then FAIL=1; cp /tmp/c1638/merged-$BASEPFX-$f /tmp/c1638/conflict-$BASEPFX-$f; fi
  done
  if [ $FAIL -eq 1 ]; then
    for f in $FILES; do cp /tmp/c1638/backup-$FEAT/$f builds/demo145/$f; done
    echo "FEATURE[$FEAT]=REBASE_NEEDED (rolled back whole)"
  else
    for f in $FILES; do cp /tmp/c1638/merged-$BASEPFX-$f builds/demo145/$f; done
    echo "FEATURE[$FEAT]=CLEAN"
  fi
}

merge_feature F98 f98 game3.js page3.html test3.mjs
echo "post-F98: F98_markers_in_game3=$(grep -c 'authprompt' builds/demo145/game3.js) F98_block_in_test=$(grep -c 'F-GAME-98' builds/demo145/test3.mjs) F52_block_in_test=$(grep -c 'F-GAME-52' builds/demo145/test3.mjs)"
merge_feature F52 f52 world.js game3.js test3.mjs
echo "post-F52: F52_block_in_test=$(grep -c 'F-GAME-52' builds/demo145/test3.mjs) F98_block_in_test=$(grep -c 'F-GAME-98' builds/demo145/test3.mjs)"
echo "--- syntax checks ---"
cp builds/demo145/game3.js /tmp/c1638/game3-check.mjs; node --check /tmp/c1638/game3-check.mjs; echo "game3_check=$?"
node --check builds/demo145/world.js; echo "world_check=$?"
node --check builds/demo145/test3.mjs; echo "test3_check=$?"
echo "--- diff vs demo142 (landed files only) ---"
for f in world.js game3.js page3.html test3.mjs; do echo "$f diff_lines_vs_demo142=$(diff builds/demo142/$f builds/demo145/$f | wc -l)"; done
echo "wt_status:"; git status --porcelain | grep -v '^??' | head; git status --porcelain | grep '^??' | head
echo "=== LAND DONE ==="
