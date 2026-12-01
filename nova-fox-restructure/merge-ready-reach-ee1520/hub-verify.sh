#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===TIME EE==="
NOW=$(date +%s); echo "date_iso=$(date -Is)"; echo "unix=$NOW EE_NOW=$(( ( NOW - 1795327200 ) / 420 + 1 ))"
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -6
echo "expected_head=8226b6ff3ae8f955850fbed9aacb0e010e362751"
echo "expected_base=97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a"
echo "head_parent=$(git rev-parse HEAD^ 2>/dev/null)"
echo "head_subject=$(git log -1 --format=%s HEAD)"
echo "base_subject=$(git log -1 --format=%s 97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a 2>/dev/null)"
echo "===STATUS==="
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain --untracked-files=no
echo "untracked_count=$(git status --porcelain | grep -c '^??')"
git status --porcelain | head -20
echo "===REBASE-NEEDED==="
ls -1 *.md
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
grep -n "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_rebase_exit=$?"
echo "===INDEX CHECK demo98==="
echo "demo98_present:"; ls -d builds/demo98 2>&1
echo "index_sha=$(sha256sum builds/demo98/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo98/index.html)"
echo "expected_index_sha=4ec8fe01eb9947e27e71af16423d3e83eb72fb8b9e5eef1a18edbc6deb2f009d"
echo "expected_index_size=6273493"
echo "stamp_valued_NF_SHIP_EE1513=$(grep -o 'NF_SHIP_EE:1513' builds/demo98/index.html | wc -l)"
echo "stamp_raw_NF_SHIP_EE=$(grep -o 'NF_SHIP_EE' builds/demo98/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo98/index.html | head -10
echo "stamp_all_unique:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo98/index.html | sort | uniq -c
grep -n "NF_SHIP_EE" builds/demo98/index.html | head -10
echo "===DELTA FOOTPRINT==="
BASE=97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a
HEAD=8226b6ff3ae8f955850fbed9aacb0e010e362751
git diff --shortstat $BASE..$HEAD
echo "total_files=$(git diff --name-only $BASE..$HEAD | wc -l)"
echo "outside_demo98_count=$(git diff --name-only $BASE..$HEAD | grep -vc '^builds/demo98/')"
echo "outside_list:"; git diff --name-only $BASE..$HEAD | grep -v '^builds/demo98/' || echo "(none)"
echo "assets_count=$(git diff --name-only $BASE..$HEAD | grep -c '^builds/demo98/assets/')"
for f in builds/demo98/world.js builds/demo98/game3.js builds/demo98/test3.mjs builds/demo98/index.html builds/demo98/lite.html builds/demo98/_built_module3.mjs; do echo "$f count=$(git diff --name-only $BASE..$HEAD | grep -c "^$f\$")"; done
echo "--- numstat totals ---"
git diff --numstat $BASE..$HEAD | awk '{ins+=$1; del+=$2; n++} END {print "files="n" insertions="ins" deletions="del}'
echo "===TIME EE END==="
NOW2=$(date +%s); echo "unix=$NOW2 EE_NOW=$(( ( NOW2 - 1795327200 ) / 420 + 1 ))"
