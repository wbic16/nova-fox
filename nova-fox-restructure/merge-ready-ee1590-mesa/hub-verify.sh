#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===TIME EE==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===REMOTES==="
git remote -v; echo "remote_exit=$?"
echo "===FETCH==="
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo:"; git ls-remote origin exo; echo "lsremote_exit=$?"
echo "===LOG -8==="
git log --oneline -8; echo "log_exit=$?"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
echo "status_porcelain_head:"; git status --porcelain | head -40
echo "===STACK POSITION MESA e80a801==="
MESA=e80a801fff42f893792ab9974c368d66479e51d4
BASE=dd3e97fdecd70805c20e58300d44e32f2e58b694
echo "mesa_commit_exists:"; git cat-file -t $MESA; echo "cat_exit=$?"
if [ "$(git rev-parse HEAD)" = "$MESA" ]; then echo "head_equals_mesa=YES"; else echo "head_equals_mesa=NO"; fi
git merge-base --is-ancestor $MESA HEAD; echo "mesa_is_ancestor_of_head_exit=$? (0=yes)"
git merge-base --is-ancestor HEAD $MESA; echo "head_is_ancestor_of_mesa_exit=$? (0=yes)"
echo "merge_base=$(git merge-base $MESA HEAD)"
echo "===INTERVENING COMMITS e80a801..HEAD==="
git log $MESA..HEAD --oneline; echo "intervening_log_exit=$?"
echo "intervening_count=$(git rev-list --count $MESA..HEAD)"
echo "===INTERVENING TOUCH demo116 / MESA files==="
git log $MESA..HEAD --name-only --pretty=format:'COMMIT %H %s' -- builds/demo116/ ; echo "touch_demo116_exit=$?"
git diff --stat $MESA HEAD -- builds/demo116/; echo "diff_demo116_exit=$?"
git log $MESA..HEAD --name-only --pretty=format:'COMMIT %H %s' | grep -E 'world\.js|game3\.js|test3\.mjs|demo116' ; echo "grep_touch_exit=$? (1=none found)"
echo "===DEMO116 VERIFY==="
ls -d builds/demo116 2>&1
echo "index_sha=$(sha256sum builds/demo116/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo116/index.html)"
echo "expected_index_sha=f0fbb2239902cbf01387bb4383229ce3d8a5f737a268876493a7a091c9e8b9fd"
echo "expected_index_size=6446350"
echo "stamp_count_1581=$(grep -o 'NF_SHIP_EE:1581' builds/demo116/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo116/index.html | head -5
echo "stamp_total_valued=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo116/index.html | wc -l)"
echo "demo116_status:"; git status --porcelain -- builds/demo116/
echo "===REBASE-NEEDED in ~/nf-repo top-level *.md==="
ls *.md 2>&1 | head -20
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
echo "rebase_total=$(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l)"
grep -h "REBASE-NEEDED" *.md 2>/dev/null | head -20
echo "===DELTA FOOTPRINT==="
echo "--- git show --stat e80a801 (tail) ---"
git show --stat $MESA | tail -40; echo "show_exit=$?"
echo "--- git show --name-only count ---"
git show --pretty=format: --name-only $MESA | grep -v '^$' | wc -l
git show --pretty=format: --name-only $MESA | grep -v '^$' | head -60
echo "--- diff stat BASE demo114 vs MESA demo116 (path-mapped attempt) ---"
git diff --stat $BASE $MESA -- builds/demo114 builds/demo116; echo "diff_stat_exit=$?"
echo "--- diff stat BASE..MESA overall ---"
git diff --stat $BASE..$MESA | tail -40; echo "diff_overall_exit=$?"
echo "--- hand-edited files existence in demo116 ---"
ls -l builds/demo116/world.js builds/demo116/game3.js builds/demo116/test3.mjs builds/demo116/build3.py builds/demo116/index.html 2>&1
echo "--- per-file diff sizes demo114->demo116 via git diff no-index style using git show ---"
for f in world.js game3.js test3.mjs build3.py; do echo "file $f:"; git diff --stat $BASE:$MESA -- 2>/dev/null | head -2; git show $BASE:builds/demo114/$f > /tmp/base-$f 2>/dev/null; echo " base_show_exit=$? size=$(stat -c %s /tmp/base-$f 2>/dev/null)"; git show $MESA:builds/demo116/$f > /tmp/mesa-$f 2>/dev/null; echo " mesa_show_exit=$? size=$(stat -c %s /tmp/mesa-$f 2>/dev/null)"; if cmp -s /tmp/base-$f /tmp/mesa-$f; then echo " identical=YES"; else echo " identical=NO diff_lines=$(diff /tmp/base-$f /tmp/mesa-$f | wc -l)"; fi; done
echo "===DONE==="
