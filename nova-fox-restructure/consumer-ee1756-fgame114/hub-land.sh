#!/bin/bash
set +e
echo "=== CONSUMER EE1756 LAND F-GAME-114 -> demo172 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "bc23c7f4084f6b8337b18ef0a492a20492f23f92" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
WT=~/nf-consumer-ee1756
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1756-consumer 2>&1; fi
git worktree add -b ee1756-consumer "$WT" bc23c7f4084f6b8337b18ef0a492a20492f23f92 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
bash copy-tree.sh builds/demo170 builds/demo172 > /tmp/c1756-copy.log 2>&1; echo "copy_exit=$?"; tail -5 /tmp/c1756-copy.log
for f in world.js test3.mjs; do cp ~/nf-build-ee1747/builds/demo171/$f builds/demo172/$f; echo "copied $f $(sha256sum builds/demo172/$f)"; done
echo "expected world=9a56c614944a0773bb0a038be1add64b0701bc4e32248c6772d7723502c8fbf9 test3=147405837dda7c76cc9e37a44d84f29c985ae231de31e45d34e0d13fc50d2d7d"
for f in game3.js build3.py page3.html; do cmp builds/demo170/$f builds/demo172/$f && echo "$f IDENTICAL_TO_170"; cmp ~/nf-build-ee1747/builds/demo171/$f builds/demo172/$f && echo "$f IDENTICAL_TO_PRODUCER171"; done
cd builds/demo172 || exit 1
python3 build3.py > /tmp/c1756-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1756-build.log
python3 build3.py --lite > /tmp/c1756-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1756-build-lite.log
sha256sum index.html lite.html _built_module3.mjs
echo "expected171_index=a7aacda78466a25ef57e7f3ddd18efb3f393d9ac82effbcc89cb667880134fba"
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo172 vs demo170 diff ---"
diff -rq builds/demo170 builds/demo172 2>/dev/null | grep -v "assets/1" | head -30
echo "--- demo172 vs demo171 diff (should be identical except assets) ---"
diff -rq builds/demo172 ~/nf-build-ee1747/builds/demo171 2>/dev/null | grep -v "assets/" | head -20; echo "diff_done"
echo "--- unit ---"
cd builds/demo172 && node test3.mjs > /tmp/c1756-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1756-unit.log | tail -3
cd "$WT"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE ==="
