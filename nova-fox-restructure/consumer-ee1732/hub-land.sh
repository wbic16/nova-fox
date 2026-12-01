#!/bin/bash
set +e
echo "=== CONSUMER EE1732 LAND F-GAME-119 grid -> demo168 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "341ed59537f0b131556f312548b47e42ff12cdde" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
WT=~/nf-consumer-ee1732
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1732-consumer 2>&1; fi
git worktree add -b ee1732-consumer "$WT" 341ed59537f0b131556f312548b47e42ff12cdde 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
bash copy-tree.sh builds/demo166 builds/demo168 > /tmp/c1732-copy.log 2>&1; echo "copy_exit=$?"; tail -5 /tmp/c1732-copy.log
for f in page3.html test3.mjs verify-grid-119.mjs; do cp ~/nf-f119-grid/builds/demo167/$f builds/demo168/$f; echo "copied $f $(sha256sum builds/demo168/$f)"; done
echo "game3_cmp (must be identical — presentation only):"; cmp builds/demo166/game3.js builds/demo168/game3.js && echo GAME3_IDENTICAL_TO_166
echo "build3_cmp:"; cmp builds/demo166/build3.py builds/demo168/build3.py && echo BUILD3_IDENTICAL
cd builds/demo168 || exit 1
python3 build3.py > /tmp/c1732-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1732-build.log
python3 build3.py --lite > /tmp/c1732-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1732-build-lite.log
sha256sum index.html lite.html _built_module3.mjs
echo "expected167_index=f0009617bd57f5f076346ef3de038530d70a6f133837133b8f60e291ac70c700"
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo168 vs demo166 diff ---"
diff -rq builds/demo166 builds/demo168 2>/dev/null | grep -v "assets/1" | head -30
echo "--- demo168 vs demo167 diff (should be identical except assets) ---"
diff -rq builds/demo168 ~/nf-f119-grid/builds/demo167 2>/dev/null | grep -v "assets/" | head -20; echo "diff165_done"
echo "--- unit ---"
cd builds/demo168 && node test3.mjs > /tmp/c1732-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1732-unit.log | tail -3
cd "$WT"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE ==="
