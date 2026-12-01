#!/bin/bash
set +e
echo "=== CONSUMER EE1450 LAND2 (repair + redo) START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "pre_reset_head=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
git reset --hard d80111da4e06dc61d92b0033f3c1f063c6542b24 2>&1 | tail -1
rm -rf builds/demo90
echo "post_reset_head=$(git rev-parse HEAD) tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l) demo90=$(ls -d builds/demo90 2>/dev/null || echo absent)"
if [ "$(git rev-parse HEAD)" != "d80111da4e06dc61d92b0033f3c1f063c6542b24" ]; then echo "RESET_MISMATCH_ABORT"; exit 1; fi
T=/tmp/nf1450; rm -rf $T; mkdir -p $T
IDW=~/nf-identity-build; EEW=~/nf-ee1427; PHW=~/nf-phantom
git -C $IDW show e0411b22d11b66425a55ac40ac98f8c52a2e86f0:builds/demo86/game3.js   > $T/id-base-game3.js
git -C $IDW show e0411b22d11b66425a55ac40ac98f8c52a2e86f0:builds/demo86/test3.mjs  > $T/id-base-test3.mjs
git -C $IDW show e0411b22d11b66425a55ac40ac98f8c52a2e86f0:builds/demo86/build3.py  > $T/id-base-build3.py
git -C $IDW show e0411b22d11b66425a55ac40ac98f8c52a2e86f0:builds/demo86/page3.html > $T/id-base-page3.html
for f in world.js game3.js test3.mjs; do
  git -C ~/nf-repo show cb394e900a8b3f3873967a65a3d466e0da1d40d8:builds/demo86/$f > $T/f60-base-$f
  git -C $EEW show f5511e3b5cd9223bb852005e73608cc3ef8f40d3:builds/demo88/$f > $T/f60-feat-$f
  git -C $EEW show f5511e3b5cd9223bb852005e73608cc3ef8f40d3:builds/demo88/$f > $T/f61-base-$f
  git -C $EEW show 1bc88264e3698ff274e6c0f3ffa8fd308c34b7dc:builds/demo88/$f > $T/f62-feat-$f
done
for f in world.js test3.mjs game3.js; do
  git -C $EEW show d28ccb512d2276d21c73db6914c4a79c575b9ddb:builds/demo88/$f > $T/f61-feat-$f
  git -C $EEW show d28ccb512d2276d21c73db6914c4a79c575b9ddb:builds/demo88/$f > $T/f62-base-$f
done
for f in game3.js world.js test3.mjs; do
  git -C $PHW show 1eb0e614c6ca1508259ba2e5d0428bbf593436ff:builds/demo89/$f > $T/f44-base-$f
done
git -C $PHW show 46d8aabe221733bdeb199b97258e4546b105a5e6:builds/demo89/test3.mjs > $T/repin-base-test3.mjs
git -C $PHW show 1eb0e614c6ca1508259ba2e5d0428bbf593436ff:builds/demo89/test3.mjs > $T/repin-feat-test3.mjs
cmp -s $T/f60-feat-world.js $T/f61-base-world.js && echo "CHAIN_OK f60/f61 world" || echo "CHAIN_DIFF f60/f61 world"
cmp -s $T/f61-feat-world.js $T/f62-base-world.js && echo "CHAIN_OK f61/f62 world" || echo "CHAIN_DIFF f61/f62 world"
cmp -s $T/f61-feat-game3.js $T/f62-base-game3.js && echo "CHAIN_OK f61/f62 game3" || echo "CHAIN_DIFF f61/f62 game3"
cmp -s $T/f60-feat-game3.js $T/f61-feat-game3.js && echo "NOTE f60 game3 == f61 game3 (F61 touches no game3, expected)"

cp -a builds/demo88 builds/demo90; echo "cp_exit=$?"
diff -rq builds/demo88 builds/demo90; echo "diff_exit=$?"
echo "demo90_cdp_sha=$(sha256sum builds/demo90/cdp_test3.mjs)"

merge_one() {
  git merge-file "$1" "$2" "$3"; rc=$?
  echo "MERGE $4 rc=$rc file=$1"
  if [ $rc -ne 0 ]; then echo "CONFLICT_IN $4 $1 rc=$rc"; grep -n '<<<<<<<' "$1" | head -10; fi
  return $rc
}
merge_union() {
  # test3 pin-append conflicts only: keep BOTH sides' appended pin blocks
  cp "$1" $T/union-try.txt
  git merge-file --union "$1" "$2" "$3"; rc=$?
  echo "MERGE_UNION $4 rc=$rc file=$1"
  if grep -q '<<<<<<<' "$1"; then echo "UNION_STILL_CONFLICTED $4"; cp $T/union-try.txt "$1"; return 1; fi
  return 0
}
snap() { mkdir -p $T/snap-$1; for f in $2; do cp builds/demo90/$f $T/snap-$1/$f 2>/dev/null; done; }
restore() { for f in $2; do cp $T/snap-$1/$f builds/demo90/$f 2>/dev/null; done; echo "RESTORED $1"; }
commit_mr() {
  git add $1 2>&1
  git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "$2" 2>&1 | tail -1
  echo "commit_now=$(git rev-parse HEAD)"
}

echo "--- MR1 PLAYER IDENTITY ---"
snap id "game3.js test3.mjs build3.py page3.html"
FAIL=0
cp $IDW/builds/demo87/identity.js builds/demo90/identity.js; echo "identity.js sha=$(sha256sum builds/demo90/identity.js)"
merge_one builds/demo90/game3.js   $T/id-base-game3.js   $IDW/builds/demo87/game3.js   "ID:game3"   || FAIL=1
merge_one builds/demo90/test3.mjs  $T/id-base-test3.mjs  $IDW/builds/demo87/test3.mjs  "ID:test3"   || FAIL=1
merge_one builds/demo90/build3.py  $T/id-base-build3.py  $IDW/builds/demo87/build3.py  "ID:build3"  || FAIL=1
merge_one builds/demo90/page3.html $T/id-base-page3.html $IDW/builds/demo87/page3.html "ID:page3"   || FAIL=1
if [ $FAIL -ne 0 ]; then echo "MR1_IDENTITY_CONFLICT_REBASE_NEEDED"; restore id "game3.js test3.mjs build3.py page3.html"; rm -f builds/demo90/identity.js; else
  grep -o "NF_SHIP_EE:[0-9]*" builds/demo90/game3.js | sort | uniq -c
  node --check builds/demo90/identity.js && echo "check identity OK"; node --check builds/demo90/game3.js && echo "check game3 OK"; node --check builds/demo90/test3.mjs && echo "check test3 OK"
  commit_mr "builds/demo90/identity.js builds/demo90/game3.js builds/demo90/test3.mjs builds/demo90/build3.py builds/demo90/page3.html" "demo90: land PLAYER IDENTITY delta (F-GAME-45/46/54/55/56/57/58) — identity.js + issuance/home/Hardcore/burn/rescue/viewport glue (consumer EE 1450; producer player-identity-build 500900f)"
fi
ls -la builds/demo90/identity.js

echo "--- MR2 F-GAME-60 ---"
snap f60 "world.js game3.js test3.mjs"
FAIL=0
merge_one builds/demo90/world.js  $T/f60-base-world.js  $T/f60-feat-world.js  "F60:world" || FAIL=1
merge_one builds/demo90/game3.js  $T/f60-base-game3.js  $T/f60-feat-game3.js  "F60:game3" || FAIL=1
if ! merge_one builds/demo90/test3.mjs $T/f60-base-test3.mjs $T/f60-feat-test3.mjs "F60:test3"; then
  echo "F60 test3 plain merge conflicted — retrying with --union (pin-append union)"
  cp $T/snap-f60/test3.mjs builds/demo90/test3.mjs
  merge_union builds/demo90/test3.mjs $T/f60-base-test3.mjs $T/f60-feat-test3.mjs "F60:test3" || FAIL=1
fi
if [ $FAIL -ne 0 ]; then echo "MR2_F60_CONFLICT_REBASE_NEEDED"; restore f60 "world.js game3.js test3.mjs"; else
  node --check builds/demo90/world.js && echo "check world OK"; node --check builds/demo90/game3.js && echo "check game3 OK"; node --check builds/demo90/test3.mjs && echo "check test3 OK"
  commit_mr "builds/demo90/world.js builds/demo90/game3.js builds/demo90/test3.mjs" "demo90: land F-GAME-60 delta — the softlock: shaft foothold spiral + Hall rifts ground at the fox's standing level (consumer EE 1450; producer ee1427-fixes f5511e3, hub-local; test3 pin-append union)"
fi

echo "--- MR3 F-GAME-61 ---"
snap f61 "world.js test3.mjs"
FAIL=0
merge_one builds/demo90/world.js  $T/f61-base-world.js  $T/f61-feat-world.js  "F61:world" || FAIL=1
if ! merge_one builds/demo90/test3.mjs $T/f61-base-test3.mjs $T/f61-feat-test3.mjs "F61:test3"; then
  echo "F61 test3 plain merge conflicted — retrying with --union (pin-append union)"
  cp $T/snap-f61/test3.mjs builds/demo90/test3.mjs
  merge_union builds/demo90/test3.mjs $T/f61-base-test3.mjs $T/f61-feat-test3.mjs "F61:test3" || FAIL=1
fi
if [ $FAIL -ne 0 ]; then echo "MR3_F61_CONFLICT_REBASE_NEEDED"; restore f61 "world.js test3.mjs"; else
  node --check builds/demo90/world.js && echo "check world OK"; node --check builds/demo90/test3.mjs && echo "check test3 OK"
  commit_mr "builds/demo90/world.js builds/demo90/test3.mjs" "demo90: land F-GAME-61 delta — Hall boss hp 6 -> 30, phase thresholds at the thirds (consumer EE 1450; producer ee1427-fixes d28ccb5, hub-local)"
fi

echo "--- MR4 F-GAME-62 ---"
snap f62 "game3.js world.js test3.mjs"
FAIL=0
merge_one builds/demo90/game3.js  $T/f62-base-game3.js  $T/f62-feat-game3.js  "F62:game3" || FAIL=1
merge_one builds/demo90/world.js  $T/f62-base-world.js  $T/f62-feat-world.js  "F62:world" || FAIL=1
if ! merge_one builds/demo90/test3.mjs $T/f62-base-test3.mjs $T/f62-feat-test3.mjs "F62:test3"; then
  echo "F62 test3 plain merge conflicted — retrying with --union (pin-append union)"
  cp $T/snap-f62/test3.mjs builds/demo90/test3.mjs
  merge_union builds/demo90/test3.mjs $T/f62-base-test3.mjs $T/f62-feat-test3.mjs "F62:test3" || FAIL=1
fi
if [ $FAIL -ne 0 ]; then echo "MR4_F62_CONFLICT_REBASE_NEEDED"; restore f62 "game3.js world.js test3.mjs"; else
  grep -c "joyAnchor" builds/demo90/world.js | sed 's/^/joyAnchor_hits /'
  node --check builds/demo90/world.js && echo "check world OK"; node --check builds/demo90/game3.js && echo "check game3 OK"; node --check builds/demo90/test3.mjs && echo "check test3 OK"
  commit_mr "builds/demo90/game3.js builds/demo90/world.js builds/demo90/test3.mjs" "demo90: land F-GAME-62 delta — Joy stays in view: front-quarter joyAnchor + follow rate 10 (consumer EE 1450; producer ee1427-fixes 1bc8826, hub-local)"
fi

echo "--- MR5 F-GAME-44 ---"
snap f44 "game3.js world.js test3.mjs"
FAIL=0
merge_one builds/demo90/game3.js  $T/f44-base-game3.js  $PHW/builds/demo89/game3.js  "F44:game3" || FAIL=1
merge_one builds/demo90/world.js  $T/f44-base-world.js  $PHW/builds/demo89/world.js  "F44:world" || FAIL=1
merge_one builds/demo90/test3.mjs $T/f44-base-test3.mjs $PHW/builds/demo89/test3.mjs "F44:test3" || FAIL=1
if [ $FAIL -ne 0 ]; then echo "MR5_F44_CONFLICT_REBASE_NEEDED"; restore f44 "game3.js world.js test3.mjs"; else
  grep -c "FIGHT_HEIGHT_TOLERANCE" builds/demo90/game3.js | sed 's/^/fight_height_tol_hits /'
  node --check builds/demo90/world.js && echo "check world OK"; node --check builds/demo90/game3.js && echo "check game3 OK"; node --check builds/demo90/test3.mjs && echo "check test3 OK"
  commit_mr "builds/demo90/game3.js builds/demo90/world.js builds/demo90/test3.mjs" "demo90: land F-GAME-44 delta — phantom fixes: fight vertical gate, front-hemisphere contact, edited-ground monster render, flicker flee law (consumer EE 1450; producer ee1440-phantom-f44 ed06e20+22dff5d)"
fi

echo "--- STACK RE-PIN check ---"
if grep -q "NF_SHIP_EE:1427" builds/demo90/test3.mjs; then
  echo "REPIN_NEEDED: applying named stack re-pin exactly as 1eb0e61"
  git merge-file builds/demo90/test3.mjs $T/repin-base-test3.mjs $T/repin-feat-test3.mjs; echo "repin_merge_rc=$?"
  grep -c "NF_SHIP_EE:1427" builds/demo90/test3.mjs | sed 's/^/literal1427_after /' || echo "literal1427_after 0 (grep rc nonzero = absent)"
  grep -n "game.match(/NF_SHIP_EE" builds/demo90/test3.mjs | head -3
  node --check builds/demo90/test3.mjs && echo "check test3 OK"
  commit_mr "builds/demo90/test3.mjs" "demo90: stack re-pin — identity stamp pin binds to the game source's own NF_SHIP_EE token (named stack re-pin, exactly as phantom 1eb0e61; consumer EE 1450)"
else
  echo "REPIN_NOT_NEEDED"
fi

echo "--- MR6 slope-probe verification ---"
echo "demo90_cdp_sha=$(sha256sum builds/demo90/cdp_test3.mjs)"
sed -n '2045,2048p' builds/demo90/cdp_test3.mjs

echo "--- COMPOSITION VERIFICATION vs phantom stacked ground truth (demo89 @ 22dff5d) ---"
for f in game3.js world.js test3.mjs; do
  if cmp -s builds/demo90/$f $PHW/builds/demo89/$f; then echo "IDENTICAL demo90/$f == demo89/$f"; else echo "DIFFERS demo90/$f vs demo89/$f: $(diff builds/demo90/$f $PHW/builds/demo89/$f | wc -l) diff-lines"; diff builds/demo90/$f $PHW/builds/demo89/$f | head -30; fi
done
cmp -s builds/demo90/identity.js $IDW/builds/demo87/identity.js && echo "IDENTICAL identity.js" || echo "DIFFERS identity.js"
cmp -s builds/demo90/build3.py $IDW/builds/demo87/build3.py && echo "IDENTICAL build3.py (vs demo87)" || echo "build3.py differs vs demo87: $(diff builds/demo90/build3.py $IDW/builds/demo87/build3.py | wc -l) diff-lines"
cmp -s builds/demo90/page3.html $IDW/builds/demo87/page3.html && echo "IDENTICAL page3.html (vs demo87)" || echo "page3.html differs vs demo87 (stamp token expected): $(diff builds/demo90/page3.html $IDW/builds/demo87/page3.html | wc -l) diff-lines"; diff builds/demo90/page3.html $IDW/builds/demo87/page3.html | head -10

echo "--- REGEN ---"
ls -la builds/demo90/identity.js || { echo "IDENTITY_JS_MISSING_ABORT_NO_COMMIT"; exit 5; }
cd builds/demo90 || exit 1
python3 build3.py --lite > /tmp/regen1450.log 2>&1; BEXIT=$?
tail -8 /tmp/regen1450.log; echo "build_exit=$BEXIT"
if [ $BEXIT -ne 0 ]; then echo "REGEN_FAILED_ABORT_NO_COMMIT"; exit 6; fi
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -i "narration" /tmp/regen1450.log | head -3
cd ~/nf-repo
git add builds/demo90
echo "regen_staged=$(git diff --cached --name-only | wc -l) files"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo90: regenerate build outputs (build3.py --lite) after identity/F60/F61/F62/F44 landings (consumer EE 1450)" 2>&1 | tail -1
echo "commit_regen=$(git rev-parse HEAD)"
git log --oneline -10
echo "tracked_dirty_after=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== LAND2 DONE ==="
