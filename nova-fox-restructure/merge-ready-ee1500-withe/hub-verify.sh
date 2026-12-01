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
echo "expected_head=2534bfef98af0fa06649786043af8390b479f1fe"
echo "expected_base=22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461"
echo "head_parent=$(git rev-parse HEAD^ 2>/dev/null)"
echo "===REBASE-NEEDED==="
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===DELTA FOOTPRINT==="
BASE=22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461
HEAD=2534bfef98af0fa06649786043af8390b479f1fe
echo "--- diff --stat ---"
git diff --stat $BASE..$HEAD
echo "--- diff --name-only ---"
git diff --name-only $BASE..$HEAD
echo "--- counts ---"
echo "total_files=$(git diff --name-only $BASE..$HEAD | wc -l)"
echo "expected_total_files=1069"
echo "outside_demo96=$(git diff --name-only $BASE..$HEAD | grep -vc '^builds/demo96/')"
echo "outside_list:"; git diff --name-only $BASE..$HEAD | grep -v '^builds/demo96/' || echo "(none)"
echo "--- hand-edited present counts ---"
for f in builds/demo96/world.js builds/demo96/game3.js builds/demo96/test3.mjs; do echo "$f count=$(git diff --name-only $BASE..$HEAD | grep -c "^$f\$")"; done
echo "--- regenerated present counts ---"
for f in builds/demo96/index.html builds/demo96/lite.html builds/demo96/_built_module3.mjs; do echo "$f count=$(git diff --name-only $BASE..$HEAD | grep -c "^$f\$")"; done
echo "assets_count=$(git diff --name-only $BASE..$HEAD | grep -c '^builds/demo96/assets/')"
echo "--- shortstat ---"
git diff --shortstat $BASE..$HEAD
echo "===INDEX CHECK==="
echo "index_sha=$(sha256sum builds/demo96/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo96/index.html)"
echo "expected_index_sha=09fd4595155197a08b4731da5a198eed8b2a5af1ed904a8447085f387c908e46"
echo "expected_index_size=6266989"
echo "stamp_count_NF_SHIP_EE1494=$(grep -o 'NF_SHIP_EE:1494' builds/demo96/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | head -5
echo "stamp_all_unique:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | sort | uniq -c
