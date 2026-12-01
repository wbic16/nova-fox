#!/bin/bash
set +e
echo "=== CONSUMER EE1657 LAND (demo154) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
if [ -d ~/nf-consumer-ee1657 ]; then git worktree remove --force ~/nf-consumer-ee1657 2>&1; git branch -D consumer-ee1657 2>&1; fi
git worktree add -b consumer-ee1657 ~/nf-consumer-ee1657 origin/exo 2>&1; echo "wt_exit=$?"
cd ~/nf-consumer-ee1657 || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
./copy-tree.sh builds/demo153 builds/demo154 2>&1 | tail -3; echo "copy_exit=$?"
ls builds/demo154/ | head -8
echo "demo154_assets:"; ls builds/demo154/assets/ | head
echo "demo154_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo154/game3.js | sort | uniq -c
mkdir -p /tmp/c1657
CUR=builds/demo154
# merge_feature NAME BASE_COMMIT BASE_TREE OTHER_COMMIT OTHER_TREE FILE...
merge_feature() {
  local NAME="$1" BC="$2" BT="$3" OC="$4" OT="$5"; shift 5
  local FAIL=0
  mkdir -p /tmp/c1657/backup-$NAME
  for f in "$@"; do cp "$CUR/$f" /tmp/c1657/backup-$NAME/$f 2>/dev/null || true; done
  for f in "$@"; do
    git show "$BC:builds/$BT/$f" > /tmp/c1657/$NAME-base-$f 2>/tmp/c1657/$NAME-base-$f.err; local BRC=$?
    git show "$OC:builds/$OT/$f" > /tmp/c1657/$NAME-other-$f 2>/tmp/c1657/$NAME-other-$f.err; local ORC=$?
    if [ $ORC -ne 0 ]; then echo "FEATURE[$NAME] $f OTHER_MISSING rc=$ORC"; FAIL=1; continue; fi
    if [ $BRC -ne 0 ]; then
      if [ -f "$CUR/$f" ]; then echo "FEATURE[$NAME] $f BASE_MISSING_BUT_CURRENT_EXISTS"; FAIL=1; continue; fi
      cp /tmp/c1657/$NAME-other-$f "$CUR/$f"; echo "FEATURE[$NAME] $f NEW_FILE_COPIED bytes=$(wc -c < $CUR/$f)"; continue
    fi
    if cmp -s /tmp/c1657/$NAME-base-$f /tmp/c1657/$NAME-other-$f; then echo "FEATURE[$NAME] $f base==other SKIP"; continue; fi
    if cmp -s "$CUR/$f" /tmp/c1657/$NAME-other-$f; then echo "FEATURE[$NAME] $f current==other SKIP"; continue; fi
    echo "FEATURE[$NAME] $f base_vs_other_diff_lines=$(diff /tmp/c1657/$NAME-base-$f /tmp/c1657/$NAME-other-$f | wc -l) cur_vs_base_diff_lines=$(diff $CUR/$f /tmp/c1657/$NAME-base-$f | wc -l)"
    git merge-file -p --diff3 "$CUR/$f" /tmp/c1657/$NAME-base-$f /tmp/c1657/$NAME-other-$f > /tmp/c1657/$NAME-merged-$f 2>/tmp/c1657/$NAME-mergeerr-$f
    local RC=$?
    local MARK=$(grep -c '^<<<<<<<' /tmp/c1657/$NAME-merged-$f)
    echo "FEATURE[$NAME] $f merge_rc=$RC conflict_markers=$MARK"
    if [ $RC -ne 0 ] || [ "$MARK" != "0" ]; then FAIL=1; cp /tmp/c1657/$NAME-merged-$f /tmp/c1657/$NAME-conflict-$f; else cp /tmp/c1657/$NAME-merged-$f "$CUR/$f"; fi
  done
  if [ $FAIL -eq 1 ]; then
    for f in "$@"; do if [ -f /tmp/c1657/backup-$NAME/$f ]; then cp /tmp/c1657/backup-$NAME/$f "$CUR/$f"; else rm -f "$CUR/$f"; fi; done
    echo "FEATURE[$NAME]=REBASE_NEEDED (rolled back whole)"
  else
    echo "FEATURE[$NAME]=CLEAN"
  fi
}
# 1. ExoSand: base demo142 @ c443d5c6ed614e9a3d58d726ed7b4a103bd88669 -> other demo149 @ 2a26ded
merge_feature EXOSAND c443d5c6ed614e9a3d58d726ed7b4a103bd88669 demo142 2a26dedddf906c117358ebf41e6a20882214cdc8 demo149 world.js game3.js test3.mjs
# 2. Atmosphere lighting: base demo148 @ 50a1987 -> other demo150 @ cab135c
merge_feature ATMO_LIGHT 50a198764a5ce7dd7d912435d7532966b8c742ec demo148 cab135c8a9835452556f09b542c19f6fba844c06 demo150 world.js game3.js test3.mjs page3.html
# 3. Atmosphere water: base demo150 @ cab135c -> other demo151 @ 8b9b35e
merge_feature ATMO_WATER cab135c8a9835452556f09b542c19f6fba844c06 demo150 8b9b35e8efd599ec1163b1f678ec51a33144ad0e demo151 world.js game3.js test3.mjs page3.html
# 4. Atmosphere wind: base demo151 @ 8b9b35e -> other demo152 @ 9b5bbc0
merge_feature ATMO_WIND 8b9b35e8efd599ec1163b1f678ec51a33144ad0e demo151 9b5bbc05aa605a68d322cc32d4964b94fc0f9750 demo152 world.js game3.js test3.mjs page3.html
# 5. Historic variants: base demo148 @ 50a1987 -> other demo150 @ 35a8677
merge_feature HISTORIC 50a198764a5ce7dd7d912435d7532966b8c742ec demo148 35a867701988724e667157d4725026ccf0229f68 demo150 page3.html game3.js test3.mjs variants-registry.json
echo "--- feature pins in landed tree ---"
echo "exosand:"; grep -c "sandGrainHash" builds/demo154/world.js; grep -c "sandGrain" builds/demo154/game3.js
echo "atmo:"; grep -c "sunDirFor" builds/demo154/world.js; grep -c "waterSurfaceY" builds/demo154/world.js; grep -c "windFor" builds/demo154/world.js; grep -c "atmoState" builds/demo154/game3.js
echo "historic:"; grep -c "NF-VARIANT-HOST\|variant-pick" builds/demo154/page3.html; ls -la builds/demo154/variants-registry.json 2>/dev/null; grep -c "F-GAME-113" builds/demo154/test3.mjs
echo "dance retained:"; grep -c "DANCE_MS" builds/demo154/game3.js
echo "--- syntax checks ---"
cp builds/demo154/game3.js /tmp/c1657/game3-check.mjs; node --check /tmp/c1657/game3-check.mjs; echo "game3_check=$?"
cp builds/demo154/world.js /tmp/c1657/world-check.mjs; node --check /tmp/c1657/world-check.mjs; echo "world_check=$?"
node --check builds/demo154/test3.mjs; echo "test3_check=$?"
python3 -c "import json; d=json.load(open('builds/demo154/variants-registry.json')); print('registry_pins', len(d.get('pins',[])))" 2>&1
echo "=== LAND DONE ==="
