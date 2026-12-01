#!/bin/bash
set +e
echo "=== CONSUMER EE1645 LAND2 (stack order F52 then F98) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1645 || exit 1
echo "pre: F98_block=$(grep -c 'F-GAME-98' builds/demo148/test3.mjs) cdp_diff_vs_demo147=$(diff builds/demo148/cdp_test3.mjs /tmp/c1645/har-other-cdp_test3.mjs | wc -l)"
# F52 sources (EE1638 provenance): base demo141 @ a55d61d, other demo142 @ ee1632-fgame52-rebase 8e8212c
for f in world.js game3.js test3.mjs; do
  git show a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4:builds/demo141/$f > /tmp/c1645/f52-base-$f; echo "f52-base-$f bytes=$(wc -c < /tmp/c1645/f52-base-$f)"
  git show ee1632-fgame52-rebase:builds/demo142/$f > /tmp/c1645/f52-other-$f; echo "f52-other-$f bytes=$(wc -c < /tmp/c1645/f52-other-$f)"
  echo "F52 $f diff_lines=$(diff /tmp/c1645/f52-base-$f /tmp/c1645/f52-other-$f | wc -l) cur_vs_f52base=$(diff builds/demo148/$f /tmp/c1645/f52-base-$f | wc -l)"
done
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
merge_feature F52 f52 world.js game3.js test3.mjs
echo "post-F52: world_diff_vs_demo145=$(diff builds/demo148/world.js /tmp/c1645/f98-base-world.js | wc -l) game3_diff_vs_demo145=$(diff builds/demo148/game3.js /tmp/c1645/f98-base-game3.js | wc -l) test3_diff_vs_demo145=$(diff builds/demo148/test3.mjs /tmp/c1645/f98-base-test3.mjs | wc -l)"
merge_feature F98 f98 game3.js page3.html test3.mjs
echo "post-F98: game3_diff_vs_demo146=$(diff builds/demo148/game3.js /tmp/c1645/f98-other-game3.js | wc -l) page3_diff_vs_demo146=$(diff builds/demo148/page3.html /tmp/c1645/f98-other-page3.html | wc -l) test3_diff_vs_demo146=$(diff builds/demo148/test3.mjs /tmp/c1645/f98-other-test3.mjs | wc -l) world_diff_vs_demo146=$(diff builds/demo148/world.js /tmp/c1645/f98-other-world.js | wc -l)"
echo "F98_block=$(grep -c 'F-GAME-98' builds/demo148/test3.mjs) (demo146 has 24) F52_block=$(grep -c 'F-GAME-52' builds/demo148/test3.mjs) (demo146 has 35)"
echo "--- syntax checks ---"
cp builds/demo148/game3.js /tmp/c1645/game3-check.mjs; node --check /tmp/c1645/game3-check.mjs; echo "game3_check=$?"
node --check builds/demo148/world.js; echo "world_check=$?"
node --check builds/demo148/test3.mjs; echo "test3_check=$?"
node --check builds/demo148/cdp_test3.mjs; echo "cdp_check=$?"
echo "--- diff vs demo142 ---"
for f in world.js game3.js page3.html test3.mjs cdp_test3.mjs; do echo "$f diff_lines_vs_demo142=$(diff builds/demo142/$f builds/demo148/$f | wc -l)"; done
echo "=== LAND2 DONE ==="
