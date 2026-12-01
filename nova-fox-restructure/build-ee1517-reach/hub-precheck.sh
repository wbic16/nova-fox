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
ls -ld builds/demo98 2>&1 || echo "demo98 ABSENT"
ls -ld builds/demo97
sha256sum builds/demo97/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo97/index.html | sort | uniq -c
echo "EXPECT_HEAD=97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a"
python3 -c "import time; print('EE_NOW', int((time.time()-1795327200)//420)+1)"
git log --oneline -3
