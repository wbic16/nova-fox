#!/bin/bash
set +e
echo "=== CONSUMER EE1726 LAND F-GAME-120 -> demo166 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "a3457289e092ec2af9f1935e0d7ea0e0c58fe026" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
WT=~/nf-consumer-ee1726
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1726-consumer 2>&1; fi
git worktree add -b ee1726-consumer "$WT" a3457289e092ec2af9f1935e0d7ea0e0c58fe026 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
bash copy-tree.sh builds/demo164 builds/demo166 > /tmp/c1726-copy.log 2>&1; echo "copy_exit=$?"; tail -5 /tmp/c1726-copy.log
for f in world.js game3.js test3.mjs; do cp ~/nf-build-ee1721/builds/demo165/$f builds/demo166/$f; echo "copied $f $(sha256sum builds/demo166/$f)"; done
echo "page3_cmp:"; cmp builds/demo164/page3.html builds/demo166/page3.html && echo PAGE3_IDENTICAL_TO_164
echo "build3_cmp:"; cmp builds/demo164/build3.py builds/demo166/build3.py && echo BUILD3_IDENTICAL
cd builds/demo166 || exit 1
python3 build3.py > /tmp/c1726-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1726-build.log
python3 build3.py --lite > /tmp/c1726-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1726-build-lite.log
sha256sum index.html lite.html _built_module3.mjs
echo "expected165_index=29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2"
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo166 vs demo164 diff ---"
diff -rq builds/demo164 builds/demo166 2>/dev/null | grep -v "assets/1" | head -30
echo "--- demo166 vs demo165 diff (should be identical except assets) ---"
diff -rq builds/demo166 ~/nf-build-ee1721/builds/demo165 2>/dev/null | grep -v "assets/" | head -20; echo "diff165_done"
echo "--- unit ---"
cd builds/demo166 && node test3.mjs > /tmp/c1726-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1726-unit.log | tail -3
cd "$WT"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE ==="
