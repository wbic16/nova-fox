#!/bin/bash
set +e
echo "=== PRODUCER EE1640 F98-FRESH WORK (copy+merge) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "--- demo146 free re-check (local branches + remote refs) ---"
for ref in $(git for-each-ref --format='%(refname)' refs/heads/) $(git ls-remote origin 'refs/heads/*' | awk '{print $1}'); do git ls-tree --name-only $ref builds/ 2>/dev/null | grep -qx 'builds/demo146' && echo "demo146 TAKEN at $ref"; done
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo146" ] && echo "demo146 ON DISK $wt"; done
echo "demo146_check_done"
[ -d ~/nf-producer-ee1640-f98fresh ] && { echo "WT_EXISTS_ABORT"; exit 1; }
git worktree add --detach ~/nf-producer-ee1640-f98fresh b32bf55519a54cf2659deba2ceb0e02f745e6f13 2>&1; echo "wt_exit=$?"
cd ~/nf-producer-ee1640-f98fresh || exit 1
echo "wt_head=$(git rev-parse HEAD) status_lines=$(git status --porcelain | wc -l)"
ls builds/
./copy-tree.sh builds/demo145 builds/demo146 2>&1; echo "copy_exit=$?"
echo "demo146_index_sha_pre=$(sha256sum builds/demo146/index.html)"
echo "demo146_snapshot_dirs=$(find builds/demo146/assets -maxdepth 1 -type d -regex '.*/[0-9]+' | wc -l)"
echo "demo146_vs_demo145_source_diffs:"
for f in game3.js page3.html test3.mjs world.js; do echo "$f diff_lines=$(diff builds/demo145/$f builds/demo146/$f | wc -l)"; done
mkdir -p /tmp/p1640
git show consumer-ee1633:builds/demo143/game3.js > /tmp/p1640/base-game3.js
git show consumer-ee1633:builds/demo143/page3.html > /tmp/p1640/base-page3.html
git show consumer-ee1633:builds/demo143/test3.mjs > /tmp/p1640/base-test3.mjs
git show ee1637-fgame98-rebase:builds/demo144/game3.js > /tmp/p1640/other-game3.js
git show ee1637-fgame98-rebase:builds/demo144/page3.html > /tmp/p1640/other-page3.html
git show ee1637-fgame98-rebase:builds/demo144/test3.mjs > /tmp/p1640/other-test3.mjs
echo "--- delta sizes base->other ---"
for f in game3.js page3.html test3.mjs; do echo "F98 $f diff_lines=$(diff /tmp/p1640/base-$f /tmp/p1640/other-$f | wc -l) check_base=$(grep -c 'check(' /tmp/p1640/base-$f) check_other=$(grep -c 'check(' /tmp/p1640/other-$f)"; done
echo "--- current(demo146) check counts ---"
for f in game3.js page3.html test3.mjs; do echo "cur $f check=$(grep -c 'check(' builds/demo146/$f) diff_vs_base=$(diff builds/demo146/$f /tmp/p1640/base-$f | wc -l)"; done
echo "--- game3 union-point probe ---"
echo "base authprompt lines:"; grep -n 'authprompt' /tmp/p1640/base-game3.js | head -5
echo "other authprompt lines:"; grep -n 'authprompt' /tmp/p1640/other-game3.js | head -5
echo "cur authprompt lines:"; grep -n 'authprompt' builds/demo146/game3.js | head -5
echo "cur F93 markers: $(grep -c 'F-GAME-93' builds/demo146/game3.js) base F93: $(grep -c 'F-GAME-93' /tmp/p1640/base-game3.js) other F93: $(grep -c 'F-GAME-93' /tmp/p1640/other-game3.js)"
for f in game3.js page3.html test3.mjs; do
  git merge-file -p --diff3 builds/demo146/$f /tmp/p1640/base-$f /tmp/p1640/other-$f > /tmp/p1640/merged-$f 2>/tmp/p1640/mergeerr-$f
  RC=$?
  MARK=$(grep -c '^<<<<<<<' /tmp/p1640/merged-$f)
  echo "MERGE $f rc=$RC markers=$MARK merged_check=$(grep -c 'check(' /tmp/p1640/merged-$f)"
  cp /tmp/p1640/merged-$f /tmp/p1640/merged-$f.saved
done
echo "--- EOF tail structure of merged test3 (block markers) ---"
grep -n 'F-GAME-52\|F-GAME-98\|F-GAME-93\|F-GAME-94\|F-GAME-97\|PRESENCE' /tmp/p1640/merged-test3.mjs | tail -20
echo "merged_test3_check=$(grep -c 'check(' /tmp/p1640/merged-test3.mjs)"
echo "cur_test3_check=$(grep -c 'check(' builds/demo146/test3.mjs)"
echo "=== WORK DONE ==="
