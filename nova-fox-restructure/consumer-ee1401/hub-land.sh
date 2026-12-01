#!/bin/bash
set +e
echo "=== CONSUMER EE1401 LAND WORKSHOP + BUILD DEMO80 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" != "0" ]; then echo "TRACKED_DIRTY STOP"; exit 3; fi
FILES="world.js game3.js page3.html test3.mjs index.html _built_module3.mjs"
OK=1
for f in $FILES; do
  cp ~/nf-workshop/builds/demo78/$f builds/demo78/$f || OK=0
  A=$(sha256sum ~/nf-workshop/builds/demo78/$f | awk '{print $1}')
  B=$(sha256sum builds/demo78/$f | awk '{print $1}')
  echo "land $f ws=$A repo=$B"
  [ "$A" = "$B" ] || { echo "HASH_MISMATCH $f STOP"; OK=0; }
done
[ "$OK" = "1" ] || { echo "LAND_FAILED"; git checkout -- builds/demo78; exit 3; }
echo "lite_check ws=$(sha256sum ~/nf-workshop/builds/demo78/lite.html) repo=$(sha256sum builds/demo78/lite.html)"
echo "changed_files:"; git status --porcelain -- builds/demo78
git add builds/demo78/world.js builds/demo78/game3.js builds/demo78/page3.html builds/demo78/test3.mjs builds/demo78/index.html builds/demo78/_built_module3.mjs
echo "staged:"; git diff --cached --name-only
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo78: consumer landing of portal 168 Workshop tree delta (00a1f63, EE 1395 MR)" 2>&1 | tail -3
echo "landing_commit=$(git rev-parse HEAD)"
git show --stat HEAD | head -15
echo "--- produce demo80 ---"
if [ -e builds/demo80 ]; then echo "DEMO80_EXISTS STOP"; exit 3; fi
cp -a builds/demo78 builds/demo80; echo "copy_exit=$?"
cp builds/demo79/cdp_test3.mjs builds/demo80/cdp_test3.mjs; echo "cdp_copy_exit=$?"
echo "demo80_cdp_sha=$(sha256sum builds/demo80/cdp_test3.mjs)"
echo "demo80_index_sha=$(sha256sum builds/demo80/index.html)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo80/index.html | sort | uniq -c
diff -rq builds/demo78 builds/demo80; echo "diff78_80_exit=$?"
git add builds/demo80
echo "demo80_staged_count=$(git diff --cached --name-only | wc -l)"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo80: consumer build tree = landed demo78 (Workshop) + demo79 cdp_test3.mjs (#24)" 2>&1 | tail -3
echo "demo80_commit=$(git rev-parse HEAD)"
git log --oneline -4
echo "=== LAND+BUILD DONE (not pushed yet) ==="
