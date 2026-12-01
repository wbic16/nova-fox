#!/bin/bash
set +e
echo "=== CONSUMER EE1805 LAND smallone -> demo180 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "e3e9c39227dff607d647d8ead59eddb3ef031f08" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
WT=~/nf-consumer-ee1805
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1805-consumer 2>&1; fi
git worktree add -b ee1805-consumer "$WT" e3e9c39227dff607d647d8ead59eddb3ef031f08 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
sha256sum builds/demo178/world.js builds/demo178/game3.js builds/demo178/test3.mjs builds/demo178/build3.py builds/demo178/page3.html
bash copy-tree.sh builds/demo178 builds/demo180 > /tmp/c1805-copy.log 2>&1; echo "copy_exit=$?"; tail -5 /tmp/c1805-copy.log
for f in world.js game3.js test3.mjs; do cp ~/nf-build-ee1797/builds/demo179/$f builds/demo180/$f; echo "copied $f $(sha256sum builds/demo180/$f)"; done
echo "expected world=64dc3b77581966a822a121c24a0e468ddd464195a482de0330bdb0ac00829f56 game3=58bdf83c5513e6f3004154a3a0015fbbd1d7569e5a30b642a6c266af185099c5 test3=dabfc0832c645767a0cd0a0a0ec600f12740844b15711bcc157ba83c8f2dd325"
for f in build3.py page3.html; do cmp builds/demo178/$f builds/demo180/$f && echo "$f IDENTICAL_TO_176"; cmp ~/nf-build-ee1797/builds/demo179/$f builds/demo180/$f && echo "$f IDENTICAL_TO_PRODUCER177"; done
cd builds/demo180 || exit 1
python3 build3.py > /tmp/c1805-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1805-build.log
python3 build3.py --lite > /tmp/c1805-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1805-build-lite.log
sha256sum index.html lite.html _built_module3.mjs
echo "expected177_index=884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63 lite=e98a48b282522376c0f6cbc8aecb07fb22b3c869c048c80ba8d797bc58a3cb77"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo180 vs demo178 diff ---"
diff -rq builds/demo178 builds/demo180 2>/dev/null | grep -v "assets/1" | head -30
echo "--- demo180 vs demo179 diff (should be identical except assets) ---"
diff -rq builds/demo180 ~/nf-build-ee1797/builds/demo179 2>/dev/null | grep -v "assets/" | head -20; echo "diff_done"
echo "--- unit ---"
cd builds/demo180 && node test3.mjs > /tmp/c1805-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1805-unit.log | tail -3
cd "$WT"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE ==="
