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
ls -ld builds/demo99 2>&1 || echo "demo99 ABSENT"
ls -ld builds/demo98
sha256sum builds/demo98/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo98/index.html | sort | uniq -c
grep -c "NF_SHIP_EE:1522" builds/demo98/index.html
echo "EXPECT_HEAD=bd6e4471250c2527cd42304d9e3e3e07a67adad1"
echo "EXPECT_SHA=54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9"
python3 -c "import time; print('EE_NOW', int((time.time()-1795327200)//420)+1)"
git log --oneline -3
wc -l builds/demo98/world.js builds/demo98/game3.js builds/demo98/test3.mjs
sha256sum builds/demo98/build3.py
