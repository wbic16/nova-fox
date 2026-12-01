#!/bin/bash
set +e
echo "=== CONSUMER EE1645 LAND START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "lsremote_exo_pre=$(git ls-remote origin exo)"
[ -d ~/nf-consumer-ee1645 ] && { echo "WT_EXISTS_ABORT"; exit 1; }
git worktree add -b consumer-ee1645 ~/nf-consumer-ee1645 c443d5c6ed614e9a3d58d726ed7b4a103bd88669 2>&1; echo "wt_exit=$?"
cd ~/nf-consumer-ee1645 || exit 1
echo "wt_head=$(git rev-parse HEAD) branch=$(git branch --show-current) status=$(git status --porcelain | wc -l)"
./copy-tree.sh builds/demo142 builds/demo148 2>&1; echo "copy_exit=$?"
echo "demo148_index_sha_pre=$(sha256sum builds/demo148/index.html)"
echo "demo148_snapshot_dirs=$(find builds/demo148/assets -maxdepth 1 -type d -regex '.*/[0-9]+' | wc -l)"
mkdir -p /tmp/c1645
# delta sources: F98 base = demo145 @ b32bf55 (consumer-ee1638), other = demo146 @ 1b6b167
for f in game3.js page3.html test3.mjs world.js cdp_test3.mjs; do
  git show consumer-ee1638:builds/demo145/$f > /tmp/c1645/f98-base-$f 2>/dev/null; echo "f98-base-$f bytes=$(wc -c < /tmp/c1645/f98-base-$f)"
  git show ee1641-fgame98-rebase-fresh:builds/demo146/$f > /tmp/c1645/f98-other-$f 2>/dev/null; echo "f98-other-$f bytes=$(wc -c < /tmp/c1645/f98-other-$f)"
done
git show ee1641-fgame98-rebase-fresh:builds/demo146/cdp_test3.mjs > /tmp/c1645/har-base-cdp_test3.mjs; echo "har-base bytes=$(wc -c < /tmp/c1645/har-base-cdp_test3.mjs)"
git show ee1645-door-harness-fix:builds/demo147/cdp_test3.mjs > /tmp/c1645/har-other-cdp_test3.mjs; echo "har-other bytes=$(wc -c < /tmp/c1645/har-other-cdp_test3.mjs)"
echo "--- delta sizes ---"
for f in game3.js page3.html test3.mjs; do echo "F98STACK $f base145->other146 diff_lines=$(diff /tmp/c1645/f98-base-$f /tmp/c1645/f98-other-$f | wc -l)"; done
echo "HARNESS cdp diff_lines=$(diff /tmp/c1645/har-base-cdp_test3.mjs /tmp/c1645/har-other-cdp_test3.mjs | wc -l)"
echo "--- current(demo148) vs f98 base(demo145) ---"
for f in game3.js page3.html test3.mjs world.js; do echo "cur_vs_base $f diff_lines=$(diff builds/demo148/$f /tmp/c1645/f98-base-$f | wc -l)"; done
echo "cur_cdp_vs_harbase diff_lines=$(diff builds/demo148/cdp_test3.mjs /tmp/c1645/har-base-cdp_test3.mjs | wc -l)"
echo "cur_cdp_vs_f98base diff_lines=$(diff builds/demo148/cdp_test3.mjs /tmp/c1645/f98-base-cdp_test3.mjs | wc -l)"

merge_feature() {
  FEAT=$1; BASEPFX=$2; shift 2; FILES="$@"
  echo "--- MERGE $FEAT files: $FILES ---"
  mkdir -p /tmp/c1645/backup-$FEAT
  for f in $FILES; do cp builds/demo148/$f /tmp/c1645/backup-$FEAT/$f; done
  FAIL=0
  for f in $FILES; do
    git merge-file -p --diff3 builds/demo148/$f /tmp/c1645/$BASEPFX-base-$f /tmp/c1645/$BASEPFX-other-$f > /tmp/c1645/merged-$BASEPFX-$f 2>/tmp/c1645/mergeerr-$BASEPFX-$f
    RC=$?
    MARK=$(grep -c '^<<<<<<<' /tmp/c1645/merged-$BASEPFX-$f)
    echo "$FEAT $f merge_rc=$RC conflict_markers=$MARK"
    if [ $RC -ne 0 ] || [ "$MARK" != "0" ]; then FAIL=1; cp /tmp/c1645/merged-$BASEPFX-$f /tmp/c1645/conflict-$BASEPFX-$f; fi
  done
  if [ $FAIL -eq 1 ]; then
    for f in $FILES; do cp /tmp/c1645/backup-$FEAT/$f builds/demo148/$f; done
    echo "FEATURE[$FEAT]=REBASE_NEEDED (rolled back whole)"
  else
    for f in $FILES; do cp /tmp/c1645/merged-$BASEPFX-$f builds/demo148/$f; done
    echo "FEATURE[$FEAT]=CLEAN"
  fi
}

merge_feature F98STACK f98 game3.js page3.html test3.mjs
echo "post-F98STACK: F98_block=$(grep -c 'F-GAME-98' builds/demo148/test3.mjs) F52_block=$(grep -c 'F-GAME-52' builds/demo148/test3.mjs) world_diff_vs_demo146=$(diff builds/demo148/world.js /tmp/c1645/f98-other-world.js | wc -l) game3_diff_vs_demo146=$(diff builds/demo148/game3.js /tmp/c1645/f98-other-game3.js | wc -l) test3_diff_vs_demo146=$(diff builds/demo148/test3.mjs /tmp/c1645/f98-other-test3.mjs | wc -l) page3_diff_vs_demo146=$(diff builds/demo148/page3.html /tmp/c1645/f98-other-page3.html | wc -l)"
# harness delta: base/other use har- prefix files; emulate merge_feature with custom names
echo "--- MERGE HARNESS cdp_test3.mjs ---"
mkdir -p /tmp/c1645/backup-HARNESS; cp builds/demo148/cdp_test3.mjs /tmp/c1645/backup-HARNESS/cdp_test3.mjs
git merge-file -p --diff3 builds/demo148/cdp_test3.mjs /tmp/c1645/har-base-cdp_test3.mjs /tmp/c1645/har-other-cdp_test3.mjs > /tmp/c1645/merged-har-cdp_test3.mjs 2>/tmp/c1645/mergeerr-har
RC=$?; MARK=$(grep -c '^<<<<<<<' /tmp/c1645/merged-har-cdp_test3.mjs)
echo "HARNESS cdp_test3.mjs merge_rc=$RC conflict_markers=$MARK"
if [ $RC -ne 0 ] || [ "$MARK" != "0" ]; then cp /tmp/c1645/backup-HARNESS/cdp_test3.mjs builds/demo148/cdp_test3.mjs; echo "FEATURE[HARNESS]=REBASE_NEEDED (rolled back)"; cp /tmp/c1645/merged-har-cdp_test3.mjs /tmp/c1645/conflict-har-cdp_test3.mjs; else cp /tmp/c1645/merged-har-cdp_test3.mjs builds/demo148/cdp_test3.mjs; echo "FEATURE[HARNESS]=CLEAN"; fi
echo "post-HARNESS: cdp_diff_vs_demo147=$(diff builds/demo148/cdp_test3.mjs /tmp/c1645/har-other-cdp_test3.mjs | wc -l) doorSnap_count=$(grep -c 'doorSnap' builds/demo148/cdp_test3.mjs)"
echo "--- syntax checks ---"
cp builds/demo148/game3.js /tmp/c1645/game3-check.mjs; node --check /tmp/c1645/game3-check.mjs; echo "game3_check=$?"
node --check builds/demo148/world.js; echo "world_check=$?"
node --check builds/demo148/test3.mjs; echo "test3_check=$?"
node --check builds/demo148/cdp_test3.mjs; echo "cdp_check=$?"
echo "--- diff vs demo142 ---"
for f in world.js game3.js page3.html test3.mjs cdp_test3.mjs; do echo "$f diff_lines_vs_demo142=$(diff builds/demo142/$f builds/demo148/$f | wc -l)"; done
echo "wt_status:"; git status --porcelain | head
echo "=== LAND DONE ==="
