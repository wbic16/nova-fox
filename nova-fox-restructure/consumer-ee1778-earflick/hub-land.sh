#!/bin/bash
set +e
echo "=== CONSUMER EE1778 LAND ear-flick -> demo176 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "07369836a7a2ccac2c01de9a1aa102662d1c3018" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
WT=~/nf-consumer-ee1778
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1778-consumer 2>&1; fi
git worktree add -b ee1778-consumer "$WT" 07369836a7a2ccac2c01de9a1aa102662d1c3018 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
bash copy-tree.sh builds/demo174 builds/demo176 > /tmp/c1778-copy.log 2>&1; echo "copy_exit=$?"; tail -5 /tmp/c1778-copy.log
for f in game3.js test3.mjs; do cp ~/nf-build-ee1773/builds/demo175/$f builds/demo176/$f; echo "copied $f $(sha256sum builds/demo176/$f)"; done
echo "expected game3=4d037d1c09e4b2c1665828985202762d41ac650a35910f47571a094c71231af6 test3=5f9f09fbd5f92c0970483fa2ccda38770c55885c1db0fb6850e194014c7d1926 world_unchanged=5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25"
for f in build3.py page3.html; do cmp builds/demo174/$f builds/demo176/$f && echo "$f IDENTICAL_TO_174"; cmp ~/nf-build-ee1773/builds/demo175/$f builds/demo176/$f && echo "$f IDENTICAL_TO_PRODUCER175"; done
cd builds/demo176 || exit 1
python3 build3.py > /tmp/c1778-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1778-build.log
python3 build3.py --lite > /tmp/c1778-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1778-build-lite.log
sha256sum index.html lite.html _built_module3.mjs
echo "expected175_index=4b3cd43d1f0f22f7d4f5ed3a4b0963ab8fc754c168b6d8ff1b7dd56894978053"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo176 vs demo174 diff ---"
diff -rq builds/demo174 builds/demo176 2>/dev/null | grep -v "assets/1" | head -30
echo "--- demo176 vs demo175 diff (should be identical except assets) ---"
diff -rq builds/demo176 ~/nf-build-ee1773/builds/demo175 2>/dev/null | grep -v "assets/" | head -20; echo "diff_done"
echo "--- unit ---"
cd builds/demo176 && node test3.mjs > /tmp/c1778-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1778-unit.log | tail -3
cd "$WT"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE ==="
