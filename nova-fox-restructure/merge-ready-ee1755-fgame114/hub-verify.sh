#!/bin/bash
set +e
EXPECTED_BASE=bc23c7f4084f6b8337b18ef0a492a20492f23f92
EXPECTED_COMMIT=0689864350cb77e0b8b53c953e97fcb8379b0c10
EXPECTED_SHA=a7aacda78466a25ef57e7f3ddd18efb3f393d9ac82effbcc89cb667880134fba
echo "===TIME EE START==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "hostname=$(hostname) whoami=$(whoami)"
echo "===1 FETCH / EXO HEAD in ~/nf-build-ee1747==="
cd ~/nf-build-ee1747 || { echo "CD_FAIL nf-build-ee1747"; exit 9; }
echo "worktree_pwd=$(pwd)"
echo "branch=$(git rev-parse --abbrev-ref HEAD 2>&1)"
echo "head_before_fetch=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_before_fetch=$(git rev-parse origin/exo 2>&1)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "head_after_fetch=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_after_fetch=$(git rev-parse origin/exo 2>&1)"
echo "lsremote_exo:"
git ls-remote origin exo 2>&1; echo "lsremote_exo_exit=$?"
echo "lsremote_feature_branch:"
git ls-remote origin ee1747-fgame114-guardian-wall 2>&1; echo "lsremote_feature_exit=$?"
echo "expected_base=$EXPECTED_BASE"
echo "expected_commit=$EXPECTED_COMMIT"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ]; then echo "EXO_MOVED=NO"; else echo "EXO_MOVED=YES"; fi
echo "head_log:"
git log --oneline -5 2>&1
echo "origin_log:"
git log --oneline -5 origin/exo 2>&1
echo "===2 GIT STATUS / ANCESTRY==="
git status 2>&1
echo "--- porcelain ---"
git status --porcelain 2>&1; echo "status_porcelain_exit=$?"
echo "porcelain_count=$(git status --porcelain 2>&1 | wc -l)"
echo "porcelain_tracked=$(git status --porcelain --untracked-files=no 2>&1 | wc -l)"
echo "merge_base_head_origin=$(git merge-base HEAD origin/exo 2>&1)"
echo "rev_list_HEAD_to_origin=$(git rev-list --count HEAD..origin/exo 2>&1)"
echo "rev_list_origin_to_HEAD=$(git rev-list --count origin/exo..HEAD 2>&1)"
echo "feature_commit_parent=$(git rev-parse ${EXPECTED_COMMIT}^ 2>&1)"
echo "feature_commit_subject:"
git log --oneline -1 $EXPECTED_COMMIT 2>&1
echo "log_origin_to_HEAD_oneline:"
git log --oneline origin/exo..HEAD 2>&1
echo "log_HEAD_range:"
git log --oneline $EXPECTED_BASE..HEAD 2>&1
if [ "$(git rev-parse ${EXPECTED_COMMIT}^ 2>&1)" = "$EXPECTED_BASE" ]; then echo "PARENT_IS_BASE=YES"; else echo "PARENT_IS_BASE=NO"; fi
if [ "$(git rev-parse HEAD 2>&1)" = "$EXPECTED_COMMIT" ]; then echo "HEAD_IS_FEATURE_COMMIT=YES"; else echo "HEAD_IS_FEATURE_COMMIT=NO"; fi
echo "===3 DEMO171 HASHES + NF_SHIP_EE==="
ls -ld builds/demo171 2>&1
for f in index.html world.js test3.mjs lite.html _built_module3.mjs game3.js build3.py page3.html; do
  echo "hash $f $(sha256sum builds/demo171/$f 2>/dev/null | cut -d' ' -f1) size=$(stat -c %s builds/demo171/$f 2>&1)"
done
echo "index_sha=$(sha256sum builds/demo171/index.html 2>/dev/null | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo171/index.html 2>&1)"
echo "expected_index_sha=$EXPECTED_SHA"
if [ "$(sha256sum builds/demo171/index.html 2>/dev/null | cut -d' ' -f1)" = "$EXPECTED_SHA" ]; then echo "SHA_MATCH=YES"; else echo "SHA_MATCH=NO"; fi
# expected per-file checks
check() { exp="$1"; file="$2"; actual=$(sha256sum "builds/demo171/$file" 2>/dev/null | cut -d' ' -f1); if [ "$actual" = "$exp" ]; then echo "MATCH $file YES"; else echo "MATCH $file NO expected=$exp actual=$actual"; fi; }
check a7aacda78466a25ef57e7f3ddd18efb3f393d9ac82effbcc89cb667880134fba index.html
check 9a56c614944a0773bb0a038be1add64b0701bc4e32248c6772d7723502c8fbf9 world.js
check 147405837dda7c76cc9e37a44d84f29c985ae231de31e45d34e0d13fc50d2d7d test3.mjs
check b73df7b23c342bf1630a7ef70d864cacfdef99067776d5d7427b0502335f9e09 lite.html
check 0271ec1a4c8dcf47c3a9ebbaeee4b0b00f54d2f85249a9a1f46720349cea3bcc _built_module3.mjs
check af5d5749678aec89f8f644b1203f85dfd38a2f818cd8556c0132304c4f02518d game3.js
check 821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537 build3.py
check 8be22b283a3acffa266b4895b980903d982bf15209362afd07da29f12f4c5a7f page3.html
for f in index.html lite.html game3.js; do
  echo "--- NF_SHIP_EE in builds/demo171/$f ---"
  echo "count_valued_$(echo $f)=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo171/$f 2>/dev/null | wc -l)"
  echo "values:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo171/$f 2>/dev/null | sort | uniq -c
  echo "count_1743_$(echo $f)=$(grep -o 'NF_SHIP_EE:1743' builds/demo171/$f 2>/dev/null | wc -l)"
done
echo "===4 DELTA FOOTPRINT demo171 vs demo170==="
ls -d builds/demo170 builds/demo171 2>&1
ls -d ~/nf-ship-ee1743/builds/demo170 2>&1
if [ -d builds/demo170 ]; then D170=builds/demo170; echo "D170_SOURCE=same_worktree builds/demo170";
elif [ -d ~/nf-ship-ee1743/builds/demo170 ]; then D170=$HOME/nf-ship-ee1743/builds/demo170; echo "D170_SOURCE=ship_worktree ~/nf-ship-ee1743/builds/demo170";
else echo "D170_SOURCE=NONE"; D170=""; fi
echo "D170=$D170"
if [ -n "$D170" ]; then
  echo "--- diff -rq raw ---"
  diff -rq "$D170" builds/demo171 2>&1 | head -300; echo "diff_rq_done"
  echo "diff_rq_count_all=$(diff -rq "$D170" builds/demo171 2>&1 | wc -l)"
  echo "--- diff -rq excluding assets ---"
  diff -rq "$D170" builds/demo171 2>&1 | grep -v 'assets/'; echo "filtered_done"
  echo "diff_rq_count_excl_assets=$(diff -rq "$D170" builds/demo171 2>&1 | grep -v 'assets/' | wc -l)"
  echo "--- assets/1743 detail ---"
  if [ -d "$D170/assets/1743" ] && [ -d builds/demo171/assets/1743 ]; then diff -rq "$D170/assets/1743" builds/demo171/assets/1743 2>&1 | head -100; echo "assets_1743_diff_count=$(diff -rq "$D170/assets/1743" builds/demo171/assets/1743 2>&1 | wc -l)"; else echo "assets_1743_one_or_both_absent D170_has=$(test -d "$D170/assets/1743" && echo yes || echo no) demo171_has=$(test -d builds/demo171/assets/1743 && echo yes || echo no)"; ls builds/demo171/assets/ 2>&1 | head -20; ls "$D170/assets/" 2>&1 | head -20; fi
  echo "--- per-file cmp ---"
  for f in world.js game3.js test3.mjs index.html _built_module3.mjs lite.html build3.py page3.html; do
    if [ -f "$D170/$f" ] && [ -f "builds/demo171/$f" ]; then
      if cmp -s "$D170/$f" "builds/demo171/$f"; then ident=IDENTICAL; else ident=DIFFER; fi
      echo "file $f $ident sha170=$(sha256sum "$D170/$f" | cut -d' ' -f1) sha171=$(sha256sum "builds/demo171/$f" | cut -d' ' -f1) size170=$(stat -c %s "$D170/$f") size171=$(stat -c %s "builds/demo171/$f")"
    else echo "file $f MISSING"; fi
  done
fi
echo "===5 REBASE-NEEDED scan==="
TOTAL=0
for d in ~/nf-repo ~/nf-build-ee1747 ~/nf-ship-ee1743; do
  if [ -d "$d" ]; then cd "$d"; echo "scan_dir $d head=$(git rev-parse HEAD 2>&1)"; ls *.md 2>&1 | head -40; c=$(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l); echo "scan $d count=$c"; grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_l_exit=$?"; TOTAL=$((TOTAL+c)); else echo "scan $d ABSENT"; fi
done
echo "rebase_needed_total_all=$TOTAL"
echo "===6 VERDICT INPUTS==="
cd ~/nf-build-ee1747 || exit 9
echo "worktree_HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_now=$(git rev-parse origin/exo 2>&1)"
echo "merge_base=$(git merge-base HEAD origin/exo 2>&1)"
echo "rev_HEAD_to_origin=$(git rev-list --count HEAD..origin/exo 2>&1)"
echo "rev_origin_to_HEAD=$(git rev-list --count origin/exo..HEAD 2>&1)"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ]; then echo "VERDICT_EXO=NOT_MOVED"; else echo "VERDICT_EXO=MOVED_STOP"; fi
echo "===TIME EE END==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===DONE==="
