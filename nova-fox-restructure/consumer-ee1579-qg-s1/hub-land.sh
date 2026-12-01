#!/bin/bash
set +e
echo "=== CONSUMER EE1579 QG-S1 LANDING START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
HEAD=$(git rev-parse origin/exo); echo "exo_head=$HEAD"
[ "$HEAD" = "33aeda0163a5137d60683a2bbd55649aef4dad14" ] || { echo "HEAD_MOVED_ABORT"; exit 1; }
echo "--- demo114 free check across worktrees ---"
FOUND=0
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo114" ] && { echo "demo114 EXISTS in $wt"; FOUND=1; }; done
[ "$FOUND" = "0" ] && echo "demo114 FREE everywhere" || { echo "DEMO114_TAKEN_ABORT"; exit 1; }
WT=~/nf-consumer-ee1579
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D consumer-ee1579 2>&1; fi
git worktree add -b consumer-ee1579 "$WT" origin/exo 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) status_count=$(git status --porcelain | wc -l)"
echo "--- copy head demo111 -> demo114 ---"
cp -a builds/demo111 builds/demo114; echo "cp_exit=$?"
ls builds/demo114 | head -5; echo "demo114_files=$(find builds/demo114 -type f | wc -l)"
echo "--- extract base (demo111 @ 3aee7e4) + producer (demo112 @ ee1576-qg-s1-seren) ---"
mkdir -p /tmp/qg-base /tmp/qg-prod
BASE=3aee7e45fc354952e9fa63da630b344d7b568533
PROD=30de59d0dbfe9b4269f87f5e805017ad345c9a8b
for f in game3.js world.js build3.py test3.mjs; do
  git show $BASE:builds/demo111/$f > /tmp/qg-base/$f 2>/tmp/qg-base/$f.err; echo "base $f bytes=$(wc -c < /tmp/qg-base/$f) err=$(cat /tmp/qg-base/$f.err)"
  git show $PROD:builds/demo112/$f > /tmp/qg-prod/$f 2>/tmp/qg-prod/$f.err; echo "prod $f bytes=$(wc -c < /tmp/qg-prod/$f) err=$(cat /tmp/qg-prod/$f.err)"
done
git show $PROD:builds/demo112/questgivers.js > /tmp/qg-prod/questgivers.js 2>/tmp/qg-prod/qg.err; echo "prod questgivers.js bytes=$(wc -c < /tmp/qg-prod/questgivers.js) err=$(cat /tmp/qg-prod/qg.err)"
echo "--- sanity: producer vs base identical for non-footprint sources? (informational diffstat) ---"
for f in game3.js world.js build3.py test3.mjs; do echo "$f: base-vs-prod changed_lines=$(diff /tmp/qg-base/$f /tmp/qg-prod/$f | wc -l)"; done
echo "--- three-way merge-file per file (current=demo114 copy of stamped head demo111) ---"
FAIL=0
for f in game3.js world.js build3.py test3.mjs; do
  cp builds/demo114/$f /tmp/qg-cur-$f
  git merge-file -p --marker-size=7 /tmp/qg-cur-$f /tmp/qg-base/$f /tmp/qg-prod/$f > /tmp/qg-merged-$f 2>/tmp/qg-merge-$f.err
  RC=$?
  MARKERS=$(grep -c '^<<<<<<<' /tmp/qg-merged-$f)
  echo "MERGE $f rc=$RC conflict_markers=$MARKERS err=$(cat /tmp/qg-merge-$f.err)"
  if [ "$RC" != "0" ] || [ "$MARKERS" != "0" ]; then echo "MERGE_NOT_CLEAN: $f"; FAIL=1; else cp /tmp/qg-merged-$f builds/demo114/$f; echo "MERGE $f APPLIED_CLEAN"; fi
done
if [ "$FAIL" = "1" ]; then echo "LANDING_FAILED_REBASE_NEEDED"; exit 2; fi
echo "--- new file questgivers.js lands as-is ---"
[ -e builds/demo114/questgivers.js ] && echo "questgivers.js ALREADY PRESENT - UNEXPECTED" || { cp /tmp/qg-prod/questgivers.js builds/demo114/questgivers.js; echo "questgivers.js COPIED bytes=$(wc -c < builds/demo114/questgivers.js)"; }
cmp -s builds/demo114/questgivers.js /tmp/qg-prod/questgivers.js && echo "questgivers_cmp_prod: IDENTICAL"
echo "--- verify merged files vs producer intent: merged should equal producer except stamp lines in game3.js ---"
for f in world.js build3.py test3.mjs; do cmp -s builds/demo114/$f /tmp/qg-prod/$f && echo "$f == producer: YES" || echo "$f == producer: NO (inspect)"; done
diff /tmp/qg-prod/game3.js builds/demo114/game3.js | head -10; echo "game3_diff_lines=$(diff /tmp/qg-prod/game3.js builds/demo114/game3.js | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo114/game3.js | sort | uniq -c
echo "--- rebuild demo114 with build3.py ---"
cd builds/demo114 || exit 1
python3 build3.py > /tmp/qg-build-ee1579.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/qg-build-ee1579.log
echo "--- node --check ---"
for f in game3.js world.js questgivers.js; do node --check $f 2>&1 && echo "check $f OK"; done
node --check test3.mjs 2>&1 && echo "check test3.mjs OK" || echo "check test3.mjs (mjs may need --input-type note)"
echo "--- NF token in built outputs (expect exactly 1x 1578, UNSTAMPED) ---"
echo "index:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
sha256sum index.html lite.html
cd "$WT" && echo "status_count=$(git status --porcelain | wc -l)"; git status --porcelain | grep -v '^?? builds/demo114/assets' | head -15
echo "=== LANDING DONE ==="
