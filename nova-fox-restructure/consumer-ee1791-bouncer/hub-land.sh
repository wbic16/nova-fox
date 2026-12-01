#!/bin/bash
set +e
echo "=== CONSUMER EE1791 LAND bouncer -> demo178 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
WT=~/nf-consumer-ee1791
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1791-consumer 2>&1; fi
git worktree add -b ee1791-consumer "$WT" 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
sha256sum builds/demo176/world.js builds/demo176/game3.js builds/demo176/test3.mjs builds/demo176/build3.py builds/demo176/page3.html
bash copy-tree.sh builds/demo176 builds/demo178 > /tmp/c1791-copy.log 2>&1; echo "copy_exit=$?"; tail -5 /tmp/c1791-copy.log
for f in world.js game3.js test3.mjs; do cp ~/nf-build-ee1783/builds/demo177/$f builds/demo178/$f; echo "copied $f $(sha256sum builds/demo178/$f)"; done
echo "expected world=744ce1ce1242ec7ec06e79f21557cd814e18cbe7d6367641a512f4c8172ad8b8 game3=56a4887d10dcc8286fadf46be4fd376c72ab93d77add6210f0cc04bddaffd853 test3=f9ba00b7891b9268c9e71417c39e3c05e13530057bb1cfd8626e4936d77945f3"
for f in build3.py page3.html; do cmp builds/demo176/$f builds/demo178/$f && echo "$f IDENTICAL_TO_176"; cmp ~/nf-build-ee1783/builds/demo177/$f builds/demo178/$f && echo "$f IDENTICAL_TO_PRODUCER177"; done
cd builds/demo178 || exit 1
python3 build3.py > /tmp/c1791-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1791-build.log
python3 build3.py --lite > /tmp/c1791-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1791-build-lite.log
sha256sum index.html lite.html _built_module3.mjs
echo "expected177_index=72ed2e47fccb8542bd508b893e1ca828556f024203818680cef765c625a2606d lite=46a02d40863973f7789783627d73c4fbcb130217e3e2bed6dae2eee7a0ee9c27"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo178 vs demo176 diff ---"
diff -rq builds/demo176 builds/demo178 2>/dev/null | grep -v "assets/1" | head -30
echo "--- demo178 vs demo177 diff (should be identical except assets) ---"
diff -rq builds/demo178 ~/nf-build-ee1783/builds/demo177 2>/dev/null | grep -v "assets/" | head -20; echo "diff_done"
echo "--- unit ---"
cd builds/demo178 && node test3.mjs > /tmp/c1791-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1791-unit.log | tail -3
cd "$WT"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE ==="
