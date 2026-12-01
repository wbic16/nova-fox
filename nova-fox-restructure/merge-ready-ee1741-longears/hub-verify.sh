#!/bin/bash
set +e
EXPECTED_BASE=5c3baaac84bbd869dff27b20bd44b2e0b9c69062
EXPECTED_SHA=881b97575fbb174396cffc3077fc619b5dfbede3ef8439b5e285974988fec870
echo "===TIME EE START==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "hostname=$(hostname) whoami=$(whoami)"
echo "===1 FETCH / EXO HEAD in ~/nf-build-ee1736==="
cd ~/nf-build-ee1736 || { echo "CD_FAIL nf-build-ee1736"; exit 9; }
echo "worktree_pwd=$(pwd)"
echo "branch=$(git rev-parse --abbrev-ref HEAD 2>&1)"
echo "head_before_fetch=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_before_fetch=$(git rev-parse origin/exo 2>&1)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "head_after_fetch=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_after_fetch=$(git rev-parse origin/exo 2>&1)"
echo "lsremote_exo:"
git ls-remote origin exo 2>&1; echo "lsremote_exit=$?"
echo "expected_base=$EXPECTED_BASE"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ]; then echo "EXO_MOVED=NO"; else echo "EXO_MOVED=YES"; fi
git log --oneline -5 2>&1
echo "origin_log:"
git log --oneline -5 origin/exo 2>&1
echo "===2 GIT STATUS / MERGE-BASE / REV-LIST==="
git status 2>&1
echo "--- porcelain ---"
git status --porcelain 2>&1; echo "status_porcelain_exit=$?"
echo "porcelain_count=$(git status --porcelain 2>&1 | wc -l)"
echo "porcelain_tracked=$(git status --porcelain --untracked-files=no 2>&1 | wc -l)"
echo "merge_base_head_origin=$(git merge-base HEAD origin/exo 2>&1)"
echo "rev_list_HEAD_to_origin=$(git rev-list --count HEAD..origin/exo 2>&1)"
echo "rev_list_origin_to_HEAD=$(git rev-list --count origin/exo..HEAD 2>&1)"
echo "===3 DEMO169 SHA256 + NF_SHIP_EE==="
ls -ld builds/demo169 2>&1
echo "index_sha=$(sha256sum builds/demo169/index.html 2>/dev/null | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo169/index.html 2>&1)"
echo "expected_index_sha=$EXPECTED_SHA"
if [ "$(sha256sum builds/demo169/index.html 2>/dev/null | cut -d' ' -f1)" = "$EXPECTED_SHA" ]; then echo "SHA_MATCH=YES"; else echo "SHA_MATCH=NO"; fi
sha256sum builds/demo169/index.html builds/demo169/lite.html builds/demo169/game3.js builds/demo169/world.js builds/demo169/test3.mjs builds/demo169/_built_module3.mjs builds/demo169/build3.py builds/demo169/page3.html 2>&1
for f in index.html lite.html game3.js; do
  echo "--- NF_SHIP_EE in builds/demo169/$f ---"
  echo "count_valued=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo169/$f 2>/dev/null | wc -l)"
  echo "values:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo169/$f 2>/dev/null | sort | uniq -c
  echo "count_1734=$(grep -o 'NF_SHIP_EE:1734' builds/demo169/$f 2>/dev/null | wc -l)"
done
echo "===4 DELTA FOOTPRINT demo169 vs demo168==="
ls -d builds/demo168 builds/demo169 2>&1
ls -d ~/nf-ship-ee1734/builds/demo168 ~/nf-repo/builds/demo168 2>&1
if [ -d builds/demo168 ]; then D168=builds/demo168; echo "D168_SOURCE=same_worktree builds/demo168";
elif [ -d ~/nf-ship-ee1734/builds/demo168 ]; then D168=$HOME/nf-ship-ee1734/builds/demo168; echo "D168_SOURCE=ship_worktree ~/nf-ship-ee1734/builds/demo168";
else echo "D168_SOURCE=NONE"; D168=""; fi
echo "D168=$D168"
if [ -n "$D168" ]; then
  echo "--- diff -rq raw ---"
  diff -rq "$D168" builds/demo169 2>&1 | head -300; echo "diff_rq_done"
  echo "diff_rq_count_all=$(diff -rq "$D168" builds/demo169 2>&1 | wc -l)"
  echo "--- diff -rq filtered assets/1734 ---"
  diff -rq "$D168" builds/demo169 2>&1 | grep -v 'assets/1734'; echo "filtered_done"
  echo "--- assets/1734 detail ---"
  if [ -d "$D168/assets/1734" ] && [ -d builds/demo169/assets/1734 ]; then diff -rq "$D168/assets/1734" builds/demo169/assets/1734 2>&1 | head -100; echo "assets_diff_count=$(diff -rq "$D168/assets/1734" builds/demo169/assets/1734 2>&1 | wc -l)"; fi
  echo "--- per-file cmp ---"
  for f in world.js game3.js test3.mjs index.html _built_module3.mjs lite.html build3.py page3.html; do
    if [ -f "$D168/$f" ] && [ -f "builds/demo169/$f" ]; then
      if cmp -s "$D168/$f" "builds/demo169/$f"; then ident=IDENTICAL; else ident=DIFFER; fi
      echo "file $f $ident sha168=$(sha256sum "$D168/$f" | cut -d' ' -f1) sha169=$(sha256sum "builds/demo169/$f" | cut -d' ' -f1) size168=$(stat -c %s "$D168/$f") size169=$(stat -c %s "builds/demo169/$f")"
    else echo "file $f MISSING"; fi
  done
  echo "--- cmp explicit build3/page3 ---"
  cmp "$D168/build3.py" builds/demo169/build3.py && echo "build3.py byte-identical cmp_exit=0" || echo "build3.py DIFFERS"
  cmp "$D168/page3.html" builds/demo169/page3.html && echo "page3.html byte-identical cmp_exit=0" || echo "page3.html DIFFERS"
fi
echo "===5 REBASE-NEEDED in ~/nf-repo top-level *.md (task-specified) + extras==="
cd ~/nf-repo || exit 9
echo "nf_repo_head=$(git rev-parse HEAD 2>&1)"
ls *.md 2>&1 | head -40
echo "files_with_match_nf_repo:"; grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_l_exit=$?"
echo "rebase_needed_count_nf_repo=$(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l)"
TOTAL=0
for d in ~/nf-repo ~/nf-ship-ee1734 ~/nf-consumer-ee1715 ~/nf-build-ee1736; do
  if [ -d "$d" ]; then cd "$d"; c=$(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l); echo "scan $d count=$c"; TOTAL=$((TOTAL+c)); else echo "scan $d ABSENT"; fi
done
echo "rebase_needed_total_all=$TOTAL"
echo "===6 VERDICT INPUTS==="
cd ~/nf-build-ee1736 || exit 9
echo "worktree_HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_now=$(git rev-parse origin/exo 2>&1)"
echo "merge_base=$(git merge-base HEAD origin/exo 2>&1)"
echo "rev_HEAD_to_origin=$(git rev-list --count HEAD..origin/exo 2>&1)"
echo "rev_origin_to_HEAD=$(git rev-list --count origin/exo..HEAD 2>&1)"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ] && [ "$(git rev-parse HEAD 2>&1)" = "$EXPECTED_BASE" ]; then echo "VERDICT=REBASE_NOOP"; else echo "VERDICT=EXO_MOVED_STOP"; fi
echo "===TIME EE END==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===DONE==="
