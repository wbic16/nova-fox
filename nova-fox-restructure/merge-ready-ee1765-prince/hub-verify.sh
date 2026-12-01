#!/bin/bash
set +e
EXPECTED_BASE=bba1e5648515553d92170dc7d25e570f029c284a
EXPECTED_COMMIT=dc65ba3e7a759bc075a5ce98ba961e4d45a6f010
EXPECTED_SHA=ba3e5cce7a82918efbbb0bdf5d1e08543351b910b46325751c0a2c7eb01c0377
EXPECTED_SIZE=6662368
echo "===TIME EE START==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "hostname=$(hostname) whoami=$(whoami)"
echo "===1 REBASE-NEEDED scan==="
TOTAL=0
for d in ~/nf-repo ~/nf-build-ee1761; do
  if [ -d "$d" ]; then cd "$d"; echo "scan_dir $d head=$(git rev-parse HEAD 2>&1)"; ls *.md 2>&1 | head -40; c=$(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l); echo "scan $d count=$c"; grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_l_exit=$?"; grep -h 'REBASE-NEEDED' *.md 2>/dev/null; TOTAL=$((TOTAL+c)); else echo "scan $d ABSENT"; fi
done
echo "rebase_needed_total=$TOTAL"
echo "===2 FETCH / EXO HEAD in ~/nf-build-ee1761==="
cd ~/nf-build-ee1761 || { echo "CD_FAIL nf-build-ee1761"; exit 9; }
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
git ls-remote origin ee1761-prince-mesa-redesign 2>&1; echo "lsremote_feature_exit=$?"
echo "expected_base=$EXPECTED_BASE"
echo "expected_commit=$EXPECTED_COMMIT"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ]; then echo "EXO_MOVED=NO"; else echo "EXO_MOVED=YES"; fi
echo "head_log:"
git log --oneline -5 2>&1
echo "origin_log:"
git log --oneline -5 origin/exo 2>&1
echo "===3 GIT STATUS / ANCESTRY==="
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
if [ "$(git rev-parse ${EXPECTED_COMMIT}^ 2>&1)" = "$EXPECTED_BASE" ]; then echo "PARENT_IS_BASE=YES"; else echo "PARENT_IS_BASE=NO"; fi
if [ "$(git rev-parse HEAD 2>&1)" = "$EXPECTED_COMMIT" ]; then echo "HEAD_IS_FEATURE_COMMIT=YES"; else echo "HEAD_IS_FEATURE_COMMIT=NO"; fi
echo "===4 DEMO173 HASH + NF_SHIP_EE==="
ls -ld builds/demo173 builds/demo172 2>&1
echo "index_sha=$(sha256sum builds/demo173/index.html 2>/dev/null | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo173/index.html 2>&1)"
echo "expected_index_sha=$EXPECTED_SHA expected_size=$EXPECTED_SIZE"
if [ "$(sha256sum builds/demo173/index.html 2>/dev/null | cut -d' ' -f1)" = "$EXPECTED_SHA" ]; then echo "SHA_MATCH=YES"; else echo "SHA_MATCH=NO"; fi
if [ "$(stat -c %s builds/demo173/index.html 2>&1)" = "$EXPECTED_SIZE" ]; then echo "SIZE_MATCH=YES"; else echo "SIZE_MATCH=NO"; fi
for f in index.html world.js test3.mjs lite.html _built_module3.mjs game3.js build3.py page3.html; do
  echo "hash $f $(sha256sum builds/demo173/$f 2>/dev/null | cut -d' ' -f1) size=$(stat -c %s builds/demo173/$f 2>&1)"
done
for f in index.html lite.html game3.js; do
  echo "--- NF_SHIP_EE in builds/demo173/$f ---"
  echo "count_valued=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo173/$f 2>/dev/null | wc -l)"
  echo "values:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo173/$f 2>/dev/null | sort | uniq -c
  echo "count_1757=$(grep -o 'NF_SHIP_EE:1757' builds/demo173/$f 2>/dev/null | wc -l)"
done
echo "===5 DELTA FOOTPRINT demo173 vs demo172==="
if [ -d builds/demo172 ]; then D172=builds/demo172; echo "D172_SOURCE=same_worktree builds/demo172"; else echo "D172_SOURCE=NONE"; D172=""; fi
echo "D172=$D172"
if [ -n "$D172" ]; then
  echo "--- diff -rq raw (top level files only via find depth check) ---"
  diff -rq "$D172" builds/demo173 2>&1 | head -300; echo "diff_rq_done"
  echo "diff_rq_count_all=$(diff -rq "$D172" builds/demo173 2>&1 | wc -l)"
  echo "--- per-file cmp ---"
  for f in world.js game3.js test3.mjs index.html _built_module3.mjs lite.html build3.py page3.html; do
    if [ -f "$D172/$f" ] && [ -f "builds/demo173/$f" ]; then
      if cmp -s "$D172/$f" "builds/demo173/$f"; then ident=IDENTICAL; else ident=DIFFER; fi
      echo "file $f $ident sha172=$(sha256sum "$D172/$f" | cut -d' ' -f1) sha173=$(sha256sum "builds/demo173/$f" | cut -d' ' -f1) size172=$(stat -c %s "$D172/$f") size173=$(stat -c %s "builds/demo173/$f")"
    else echo "file $f MISSING"; fi
  done
  echo "--- commit diff name-status base..HEAD ---"
  git diff --name-status $EXPECTED_BASE..HEAD 2>&1 | head -100
  echo "--- commit diff stat ---"
  git diff --stat $EXPECTED_BASE..HEAD 2>&1 | head -100
fi
echo "===6 VERDICT INPUTS==="
cd ~/nf-build-ee1761 || exit 9
echo "worktree_HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_now=$(git rev-parse origin/exo 2>&1)"
echo "merge_base=$(git merge-base HEAD origin/exo 2>&1)"
echo "rev_HEAD_to_origin=$(git rev-list --count HEAD..origin/exo 2>&1)"
echo "rev_origin_to_HEAD=$(git rev-list --count origin/exo..HEAD 2>&1)"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ]; then echo "VERDICT_EXO=NOT_MOVED"; else echo "VERDICT_EXO=MOVED"; fi
echo "===TIME EE END==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===DONE==="
