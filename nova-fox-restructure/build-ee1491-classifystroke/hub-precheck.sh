#!/bin/bash
set -x
cd ~/nf-repo || exit 1
echo "BRANCH=$(git rev-parse --abbrev-ref HEAD)"
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo 2>/dev/null || echo none)"
echo "LSREMOTE=$(git ls-remote origin refs/heads/exo | awk '{print $1}')"
echo "DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain --untracked-files=no
echo "REBASE_NEEDED_GREP:"
grep -l "REBASE-NEEDED" *.md 2>/dev/null | wc -l; grep -c "REBASE-NEEDED" *.md 2>/dev/null || true
ls -d builds/demo95 2>&1 || echo "demo95 ABSENT"
ls -d builds/demo94 2>&1
sha256sum builds/demo94/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo94/index.html | sort | uniq -c
grep -c "NF_SHIP_EE:1487" builds/demo94/index.html || true
# show classifyStroke
sed -n '11145,11200p' builds/demo94/game3.js
echo "--- test3 head ---"
sed -n '1,120p' builds/demo94/test3.mjs
echo "--- test3 tail ---"
tail -n 120 builds/demo94/test3.mjs
echo "--- cdp mouse triangle ---"
sed -n '740,790p' builds/demo94/cdp_test3.mjs
