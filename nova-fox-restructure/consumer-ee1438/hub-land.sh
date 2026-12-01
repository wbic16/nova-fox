#!/bin/bash
set +e
echo "=== CONSUMER EE1438 LAND START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo86 ]; then echo "DEMO86_EXISTS_ABORT"; exit 1; fi
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" != "0" ]; then echo "TRACKED_DIRTY_ABORT"; git status --porcelain | head; exit 1; fi
cp -a builds/demo85 builds/demo86; echo "cp_exit=$?"
diff -rq builds/demo85 builds/demo86; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo86_index_sha=$(sha256sum builds/demo86/index.html)"

merge_one() {
  # $1=current $2=base $3=feature $4=label
  cp "$1" /tmp/mf-current.txt
  git merge-file "$1" "$2" "$3"; rc=$?
  echo "MERGE $4 rc=$rc file=$1"
  if [ $rc -ne 0 ]; then echo "CONFLICT_IN $4 $1 rc=$rc"; grep -n '<<<<<<<' "$1" | head -20; fi
  return $rc
}
FAIL=0

echo "--- MR1 F-GAME-50 (base ~/nf-hallname/builds/demo82, feature demo83) ---"
for f in speedrun.js game3.js page3.html test3.mjs PLAN.md; do
  merge_one "builds/demo86/$f" "$HOME/nf-hallname/builds/demo82/$f" "$HOME/nf-hallname/builds/demo83/$f" "F50:$f" || FAIL=1
done
if [ $FAIL -ne 0 ]; then echo "LAND_ABORT_AT_F50"; exit 2; fi
for f in speedrun.js game3.js page3.html test3.mjs PLAN.md; do echo "F50 delta vs demo85 $f: $(diff builds/demo85/$f builds/demo86/$f | wc -l) diff-lines"; done
grep -c "The Barrow Hall" builds/demo86/game3.js builds/demo86/speedrun.js builds/demo86/page3.html || true
grep -c "The Unexpected Hall" builds/demo86/game3.js builds/demo86/speedrun.js | head -3
node --check builds/demo86/game3.js && echo "check game3 OK"; node --check builds/demo86/speedrun.js && echo "check speedrun OK"
git add builds/demo86/speedrun.js builds/demo86/game3.js builds/demo86/page3.html builds/demo86/test3.mjs builds/demo86/PLAN.md
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo86: land F-GAME-50 delta — purge 'The Barrow', the Hall is The Unexpected Hall (consumer EE 1438; producer e198dd7)" 2>&1 | tail -2
echo "commit_f50=$(git rev-parse HEAD)"

echo "--- MR2 F-GAME-52 (base ~/nf-portal52/builds/demo82, feature demo83) ---"
for f in world.js game3.js test3.mjs; do
  merge_one "builds/demo86/$f" "$HOME/nf-portal52/builds/demo82/$f" "$HOME/nf-portal52/builds/demo83/$f" "F52:$f" || FAIL=1
done
if [ $FAIL -ne 0 ]; then echo "LAND_ABORT_AT_F52"; exit 3; fi
grep -c "blade-guide" builds/demo86/world.js; grep -n "chordTarget" builds/demo86/world.js | head -3
node --check builds/demo86/world.js && echo "check world OK"; node --check builds/demo86/game3.js && echo "check game3 OK"; node --check builds/demo86/test3.mjs && echo "check test3 OK"
git add builds/demo86/world.js builds/demo86/game3.js builds/demo86/test3.mjs
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo86: land F-GAME-52 delta — portals connect realms (consumer EE 1438; producer ab70eeb+7825b2c, hub-local branch portal-routing-f52)" 2>&1 | tail -2
echo "commit_f52=$(git rev-parse HEAD)"

echo "--- MR3 F-GAME-51 (base ~/nf-accel/builds/demo83 = demo82+F-50, feature demo84) ---"
for f in world.js game3.js test3.mjs; do
  merge_one "builds/demo86/$f" "$HOME/nf-accel/builds/demo83/$f" "$HOME/nf-accel/builds/demo84/$f" "F51:$f" || FAIL=1
done
if [ $FAIL -ne 0 ]; then echo "LAND_ABORT_AT_F51"; exit 4; fi
echo "double-apply check: F-50 content present once?"
grep -c "The Unexpected Hall" builds/demo86/game3.js
grep -c "The Barrow Hall" builds/demo86/game3.js || echo "no Barrow Hall in game3 (grep rc nonzero = absent)"
grep -c "_monsterMove" builds/demo86/world.js; grep -c "MONSTER_CEILING_NORMAL" builds/demo86/world.js; grep -c "undercutRises" builds/demo86/world.js; grep -c "blade-guide" builds/demo86/world.js
node --check builds/demo86/world.js && echo "check world OK"; node --check builds/demo86/game3.js && echo "check game3 OK"; node --check builds/demo86/test3.mjs && echo "check test3 OK"
git add builds/demo86/world.js builds/demo86/game3.js builds/demo86/test3.mjs
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo86: land F-GAME-51 delta — acceleration-controlled monster motion incl EE 1429 ceiling amendment (consumer EE 1438; producer 62fc391+e1bd2d5)" 2>&1 | tail -2
echo "commit_f51=$(git rev-parse HEAD)"

echo "--- REGEN build outputs in demo86 ---"
cd builds/demo86 || exit 1
python3 build3.py --lite 2>&1 | tail -6; echo "build_exit=${PIPESTATUS[0]}"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
cd ~/nf-repo
git add builds/demo86
echo "regen_staged=$(git diff --cached --name-only | wc -l) files"
git diff --cached --name-only | grep -v "assets/" | head -20
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo86: regenerate build outputs (build3.py --lite) after F-50/F-52/F-51 landings (consumer EE 1438)" 2>&1 | tail -2
echo "commit_regen=$(git rev-parse HEAD)"
git log --oneline -6
echo "tracked_dirty_after=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== LAND DONE ==="
