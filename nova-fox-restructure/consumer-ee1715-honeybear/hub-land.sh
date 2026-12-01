#!/bin/bash
set +e
echo "=== CONSUMER EE1715 LAND honeybear -> demo164 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "9df44ecd720a8c34889b5d2a40f099b89de9aa13" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
WT=~/nf-consumer-ee1715
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1715-consumer 2>&1; fi
git worktree add -b ee1715-consumer "$WT" 9df44ecd720a8c34889b5d2a40f099b89de9aa13 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
bash copy-tree.sh builds/demo162 builds/demo164 > /tmp/c1715-copy.log 2>&1; echo "copy_exit=$?"; tail -5 /tmp/c1715-copy.log
for f in world.js game3.js test3.mjs; do cp ~/nf-build-ee1710/builds/demo163/$f builds/demo164/$f; echo "copied $f $(sha256sum builds/demo164/$f)"; done
echo "page3_cmp:"; cmp builds/demo162/page3.html builds/demo164/page3.html && echo PAGE3_IDENTICAL_TO_162
echo "build3_cmp:"; cmp builds/demo162/build3.py builds/demo164/build3.py && echo BUILD3_IDENTICAL
cd builds/demo164 || exit 1
python3 build3.py > /tmp/c1715-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1715-build.log
python3 build3.py --lite > /tmp/c1715-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1715-build-lite.log
sha256sum index.html lite.html _built_module3.mjs
echo "expected163_index=02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd"
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo164 vs demo162 diff ---"
diff -rq builds/demo162 builds/demo164 2>/dev/null | grep -v "assets/1" | head -30
echo "--- demo164 vs demo163 diff (should be identical except assets) ---"
diff -rq builds/demo164 ~/nf-build-ee1710/builds/demo163 2>/dev/null | grep -v "assets/" | head -20; echo "diff163_done"
echo "--- unit ---"
cd builds/demo164 && node test3.mjs > /tmp/c1715-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1715-unit.log | tail -3
cd "$WT"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE ==="
