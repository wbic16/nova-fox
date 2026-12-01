#!/bin/bash
set +e
echo "=== CONSUMER EE1369 LAND+BUILD START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
echo "--- semantic marker check: does demo74 carry tuning? ---"
for f in builds/demo74/world.js ~/nf-tune2/builds/demo73/world.js; do echo "FILE $f"; grep -o "FAMILIAR_RANGE_CELLS = [0-9]*" $f | head -2; grep -o "RISE_MIN_CELLS = [0-9]*" $f | head -2; grep -c "PURSUIT_CAP_CELLS" $f; done
echo "flicker74 world flicker markers: $(grep -c -i flicker builds/demo74/world.js)"
echo "flicker74 test flicker markers: $(grep -c -i flicker builds/demo74/test3.mjs)"
echo "tune2 test count markers: $(grep -c -i flicker ~/nf-tune2/builds/demo73/test3.mjs)"
echo "--- LAND MR1+MR2: fast-forward exo ebd9b62 -> b6550d4 -> c109c03 ---"
git merge --ff-only b6550d4b5654bd8238f2515023a47e3f33a00c7d 2>&1; echo "ff1_exit=$?"
echo "head_after_mr1=$(git rev-parse HEAD)"
git merge --ff-only c109c03dbdff26d90578442aca2c60af2599e726 2>&1; echo "ff2_exit=$?"
echo "head_after_mr2=$(git rev-parse HEAD)"
echo "--- create consumer tree demo75 from demo74 ---"
if [ -e builds/demo75 ]; then echo "DEMO75_EXISTS_ABORT"; exit 3; fi
cp -a builds/demo74 builds/demo75; echo "cp_exit=$?"
ls builds/demo75 | head -5
echo "--- 3-way merge logical files: base=ebd9b62 demo73, tuned=b6550d4 demo73, flicker=demo75 copy ---"
mkdir -p /tmp/nf-consumer-1369
CONFLICTS=0
for f in world.js game3.js test3.mjs; do
  git show ebd9b62:builds/demo73/$f > /tmp/nf-consumer-1369/base-$f
  git show b6550d4:builds/demo73/$f > /tmp/nf-consumer-1369/tuned-$f
  cp builds/demo75/$f /tmp/nf-consumer-1369/flicker-$f
  git merge-file -p --diff3 builds/demo75/$f /tmp/nf-consumer-1369/base-$f /tmp/nf-consumer-1369/tuned-$f > /tmp/nf-consumer-1369/merged-$f 2>/dev/null
  # git merge-file -p writes to stdout only with -p? Actually merge-file edits in place; use in-place form:
  cp /tmp/nf-consumer-1369/flicker-$f /tmp/nf-consumer-1369/work-$f
  git merge-file /tmp/nf-consumer-1369/work-$f /tmp/nf-consumer-1369/base-$f /tmp/nf-consumer-1369/tuned-$f; mc=$?
  echo "$f merge_exit=$mc (0=clean, >0=conflict count, <0=error)"
  if [ $mc -ne 0 ]; then CONFLICTS=1; grep -n "<<<<<<<" /tmp/nf-consumer-1369/work-$f | head -20; fi
  cp /tmp/nf-consumer-1369/work-$f builds/demo75/$f
done
echo "CONFLICTS=$CONFLICTS"
if [ $CONFLICTS -ne 0 ]; then echo "MERGE_CONFLICT_ABORT"; exit 4; fi
echo "--- post-merge markers in demo75 ---"
grep -o "FAMILIAR_RANGE_CELLS = [0-9]*" builds/demo75/world.js | head -2
grep -o "RISE_MIN_CELLS = [0-9]*" builds/demo75/world.js | head -2
echo "pursuit_cap=$(grep -c PURSUIT_CAP_CELLS builds/demo75/world.js) flicker_world=$(grep -c -i flicker builds/demo75/world.js) flicker_test=$(grep -c -i flicker builds/demo75/test3.mjs)"
node --check builds/demo75/world.js 2>&1; echo "check_world=$?"
node --check builds/demo75/game3.js 2>&1; echo "check_game3=$?"
echo "--- BUILD demo75 (build3.py) ---"
cd builds/demo75 || exit 1
python3 build3.py > /tmp/nf-consumer-1369/build75.log 2>&1; echo "build_exit=$?"
tail -15 /tmp/nf-consumer-1369/build75.log
ls -la index.html; sha256sum index.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "--- UNIT demo75 ---"
node test3.mjs > /tmp/nf-consumer-1369/unit75.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/nf-consumer-1369/unit75.log | tail -3
tail -3 /tmp/nf-consumer-1369/unit75.log
echo "=== LAND+BUILD DONE ==="
