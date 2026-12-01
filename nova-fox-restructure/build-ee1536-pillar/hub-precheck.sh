#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===HEAD==="
git fetch origin exo; echo "fetch_exit=$?"
echo "BRANCH=$(git rev-parse --abbrev-ref HEAD)"
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin refs/heads/exo | awk '{print $1}')"
echo "DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain --untracked-files=no
echo "REBASE_NEEDED total:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print s}'
grep -c "REBASE-NEEDED" *.md 2>/dev/null
ls -ld builds/demo100 2>&1 || echo "demo100 ABSENT"
ls -ld builds/demo99
sha256sum builds/demo99/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | sort | uniq -c
echo "EXPECT_HEAD=ffa651fbcdaa98fec6abb36f869513a3a2e6fb33"
echo "EXPECT_SHA=b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd"
python3 -c "import time; print('EE_NOW', int((time.time()-1795327200)//420)+1)"
git log --oneline -3
wc -l builds/demo99/world.js builds/demo99/game3.js builds/demo99/test3.mjs
sha256sum builds/demo99/build3.py
