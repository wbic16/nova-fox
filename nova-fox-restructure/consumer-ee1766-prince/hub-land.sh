#!/bin/bash
set +e
echo "=== CONSUMER EE1766 LAND Prince -> demo174 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "bba1e5648515553d92170dc7d25e570f029c284a" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
WT=~/nf-consumer-ee1766
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1766-consumer 2>&1; fi
git worktree add -b ee1766-consumer "$WT" bba1e5648515553d92170dc7d25e570f029c284a 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
bash copy-tree.sh builds/demo172 builds/demo174 > /tmp/c1766-copy.log 2>&1; echo "copy_exit=$?"; tail -5 /tmp/c1766-copy.log
for f in world.js game3.js test3.mjs; do cp ~/nf-build-ee1761/builds/demo173/$f builds/demo174/$f; echo "copied $f $(sha256sum builds/demo174/$f)"; done
echo "expected world=5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25 game3=e461800ae835588b4dc37f4a3c3ea53776cc38a24597d64fba9f74037d3946a5 test3=ddc985b6efc65b0d30feb4146a4115bba05cac7425b79bea31c017982eb1dd67"
for f in build3.py page3.html; do cmp builds/demo172/$f builds/demo174/$f && echo "$f IDENTICAL_TO_172"; cmp ~/nf-build-ee1761/builds/demo173/$f builds/demo174/$f && echo "$f IDENTICAL_TO_PRODUCER173"; done
cd builds/demo174 || exit 1
python3 build3.py > /tmp/c1766-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1766-build.log
python3 build3.py --lite > /tmp/c1766-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1766-build-lite.log
sha256sum index.html lite.html _built_module3.mjs
echo "expected173_index=ba3e5cce7a82918efbbb0bdf5d1e08543351b910b46325751c0a2c7eb01c0377"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo174 vs demo172 diff ---"
diff -rq builds/demo172 builds/demo174 2>/dev/null | grep -v "assets/1" | head -30
echo "--- demo174 vs demo173 diff (should be identical except assets) ---"
diff -rq builds/demo174 ~/nf-build-ee1761/builds/demo173 2>/dev/null | grep -v "assets/" | head -20; echo "diff_done"
echo "--- unit ---"
cd builds/demo174 && node test3.mjs > /tmp/c1766-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1766-unit.log | tail -3
cd "$WT"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE ==="
