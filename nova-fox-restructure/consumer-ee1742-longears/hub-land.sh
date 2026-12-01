#!/bin/bash
set +e
echo "=== CONSUMER EE1742 LAND Long-Ears -> demo170 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "5c3baaac84bbd869dff27b20bd44b2e0b9c69062" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
WT=~/nf-consumer-ee1742
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1742-consumer 2>&1; fi
git worktree add -b ee1742-consumer "$WT" 5c3baaac84bbd869dff27b20bd44b2e0b9c69062 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
bash copy-tree.sh builds/demo168 builds/demo170 > /tmp/c1742-copy.log 2>&1; echo "copy_exit=$?"; tail -5 /tmp/c1742-copy.log
for f in world.js game3.js test3.mjs; do cp ~/nf-build-ee1736/builds/demo169/$f builds/demo170/$f; echo "copied $f $(sha256sum builds/demo170/$f)"; done
echo "page3_cmp (must be identical):"; cmp builds/demo168/page3.html builds/demo170/page3.html && echo PAGE3_IDENTICAL_TO_168
echo "build3_cmp:"; cmp builds/demo168/build3.py builds/demo170/build3.py && echo BUILD3_IDENTICAL
cd builds/demo170 || exit 1
python3 build3.py > /tmp/c1742-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1742-build.log
python3 build3.py --lite > /tmp/c1742-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1742-build-lite.log
sha256sum index.html lite.html _built_module3.mjs
echo "expected169_index=881b97575fbb174396cffc3077fc619b5dfbede3ef8439b5e285974988fec870"
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo170 vs demo168 diff ---"
diff -rq builds/demo168 builds/demo170 2>/dev/null | grep -v "assets/1" | head -30
echo "--- demo170 vs demo169 diff (should be identical except assets) ---"
diff -rq builds/demo170 ~/nf-build-ee1736/builds/demo169 2>/dev/null | grep -v "assets/" | head -20; echo "diff165_done"
echo "--- unit ---"
cd builds/demo170 && node test3.mjs > /tmp/c1742-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1742-unit.log | tail -3
cd "$WT"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE ==="
