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
git log --oneline -8
echo "expected_head=e334234c2761bbe49d136b9f175b6b78e14b6fc5"
echo "expected_base=bd6e4471250c2527cd42304d9e3e3e07a67adad1"
echo "head_parent=$(git rev-parse HEAD^ 2>/dev/null)"
echo "head_subject=$(git log -1 --format=%s HEAD)"
echo "base_subject=$(git log -1 --format=%s bd6e4471250c2527cd42304d9e3e3e07a67adad1 2>/dev/null)"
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
echo "===INDEX CHECK demo99==="
echo "demo99_present:"; ls -d builds/demo99 2>&1
echo "index_sha=$(sha256sum builds/demo99/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo99/index.html)"
echo "expected_index_sha=866058b34e892f8b17316612aeae51d07567ca5b2f6c10b6310f3b83a60957e3"
echo "expected_index_size=6276820"
echo "stamp_valued_NF_SHIP_EE1522=$(grep -o 'NF_SHIP_EE:1522' builds/demo99/index.html | wc -l)"
echo "stamp_raw_NF_SHIP_EE=$(grep -o 'NF_SHIP_EE' builds/demo99/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | head -10
echo "stamp_all_unique:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | sort | uniq -c
grep -n "NF_SHIP_EE" builds/demo99/index.html | head -10
echo "===PALE DESIGN CHECKS==="
grep -c "pale" builds/demo99/world.js 2>/dev/null | sed 's/^/world_pale_count=/'
grep -n "paleRises\|kind.*pale\|'pale'\|\"pale\"" builds/demo99/world.js builds/demo99/game3.js 2>/dev/null | head -40
echo "===DELTA FOOTPRINT==="
BASE=bd6e4471250c2527cd42304d9e3e3e07a67adad1
HEAD=e334234c2761bbe49d136b9f175b6b78e14b6fc5
git diff --shortstat $BASE..$HEAD
echo "total_files=$(git diff --name-only $BASE..$HEAD | wc -l)"
echo "outside_demo99_count=$(git diff --name-only $BASE..$HEAD | grep -vc '^builds/demo99/')"
echo "outside_list:"; git diff --name-only $BASE..$HEAD | grep -v '^builds/demo99/' || echo "(none)"
echo "assets_count=$(git diff --name-only $BASE..$HEAD | grep -c '^builds/demo99/assets/')"
for f in builds/demo99/world.js builds/demo99/game3.js builds/demo99/test3.mjs builds/demo99/index.html builds/demo99/lite.html builds/demo99/_built_module3.mjs; do echo "$f count=$(git diff --name-only $BASE..$HEAD | grep -c "^$f\$")"; done
echo "--- numstat hand files ---"
git diff --numstat $BASE..$HEAD -- builds/demo99/world.js builds/demo99/game3.js builds/demo99/test3.mjs builds/demo99/index.html
echo "--- numstat totals ---"
git diff --numstat $BASE..$HEAD | awk '{ins+=$1; del+=$2; n++} END {print "files="n" insertions="ins" deletions="del}'
echo "===TIME EE END==="
NOW2=$(date +%s); echo "unix=$NOW2 EE_NOW=$(( ( NOW2 - 1795327200 ) / 420 + 1 ))"
