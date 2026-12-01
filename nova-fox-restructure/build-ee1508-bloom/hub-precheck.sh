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
echo "TOPMD:"; ls *.md
echo "REBASE_NEEDED per file:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "REBASE_NEEDED total:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print s}'
ls -ld builds/demo97 2>&1 || echo "demo97 ABSENT"
ls -ld builds/demo96
sha256sum builds/demo96/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | sort | uniq -c
echo "EXPECT_HEAD=8d9d5c83f01fc7a1cba50145daabe3e933083058"
echo "EXPECT_SHA=b31309356c57a4366b4fc6b2ffba49bd3e6d35d284066bac2e321983536ae6ba"
python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
