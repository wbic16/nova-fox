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
echo "REBASE_NEEDED per file:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "REBASE_NEEDED total:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print s}'
ls -ld builds/demo96 2>&1 || echo "demo96 ABSENT"
ls -ld builds/demo95
sha256sum builds/demo95/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo95/index.html | sort | uniq -c
echo "EXPECT_HEAD=22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461"
echo "EXPECT_SHA=4e5a596c6ca51efc95f2cc78a38ace967e4263882216de310575a137d085a168"
