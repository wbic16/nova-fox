#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===TIME EE==="
date -Is; NOW=$(date +%s); echo "unix=$NOW EE_NOW=$(( ( NOW - 1795327200 ) / 420 + 1 ))"
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
echo "expected_head=f4afc5951f2bc48752dacc995a801d423e654f30"
echo "===REBASE-NEEDED==="
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===DELTA FOOTPRINT==="
BASE=b658c761656a4a56e5546e9dc10b6938c31a7686
HEAD=f4afc5951f2bc48752dacc995a801d423e654f30
echo "--- diff --stat ---"
git diff --stat $BASE..$HEAD
echo "--- diff --name-only ---"
git diff --name-only $BASE..$HEAD
echo "--- counts ---"
echo "total_files=$(git diff --name-only $BASE..$HEAD | wc -l)"
echo "outside_demo95=$(git diff --name-only $BASE..$HEAD | grep -vc '^builds/demo95/')"
echo "outside_list:"; git diff --name-only $BASE..$HEAD | grep -v '^builds/demo95/' || echo "(none)"
echo "--- shortstat ---"
git diff --shortstat $BASE..$HEAD
echo "===INDEX CHECK==="
echo "index_sha=$(sha256sum builds/demo95/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo95/index.html)"
echo "expected_index_sha=1fda39a6e93aa2d718ed7ced410845eb418497bf33fd372f393c987868d9d765"
echo "expected_index_size=6263786"
echo "stamp_count_NF_SHIP_EE1487=$(grep -o 'NF_SHIP_EE:1487' builds/demo95/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo95/index.html | head -5
