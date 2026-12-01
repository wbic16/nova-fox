#!/bin/bash
set +e
EXPECTED_BASE=a3457289e092ec2af9f1935e0d7ea0e0c58fe026
EXPECTED_SHA=29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2
echo "===TIME EE START==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "hostname=$(hostname) whoami=$(whoami) pwd=$(pwd)"
echo "===1 FETCH / EXO HEAD in ~/nf-build-ee1721==="
cd ~/nf-build-ee1721 || { echo "CD_FAIL nf-build-ee1721"; exit 9; }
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
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ]; then echo "EXO_MOVED=NO origin_exo_equals_expected_base"; else echo "EXO_MOVED=YES origin_exo_differs_from_expected_base"; fi
git log --oneline -5 2>&1; echo "log_exit=$?"
echo "origin_log:"
git log --oneline -5 origin/exo 2>&1
echo "===2 GIT STATUS in ~/nf-build-ee1721==="
git status 2>&1
echo "--- porcelain ---"
git status --porcelain 2>&1; echo "status_porcelain_exit=$?"
echo "porcelain_count=$(git status --porcelain 2>&1 | wc -l)"
echo "porcelain_tracked=$(git status --porcelain --untracked-files=no 2>&1 | wc -l)"
echo "worktree_HEAD=$(git rev-parse HEAD 2>&1)"
echo "expected_status_only=?? builds/demo165/"
echo "===3 DEMO165 SHA256 + NF_SHIP_EE COUNTS==="
ls -ld builds/demo165 2>&1
ls -l builds/demo165/index.html builds/demo165/lite.html builds/demo165/game3.js 2>&1
echo "index_sha=$(sha256sum builds/demo165/index.html 2>&1 | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo165/index.html 2>&1)"
echo "expected_index_sha=$EXPECTED_SHA"
echo "expected_index_size=6620842"
if [ "$(sha256sum builds/demo165/index.html 2>/dev/null | cut -d' ' -f1)" = "$EXPECTED_SHA" ]; then echo "SHA_MATCH=YES"; else echo "SHA_MATCH=NO"; fi
sha256sum builds/demo165/index.html builds/demo165/lite.html builds/demo165/game3.js builds/demo165/world.js builds/demo165/test3.mjs builds/demo165/_built_module3.mjs builds/demo165/build3.py builds/demo165/page3.html 2>&1
for f in index.html lite.html game3.js; do
  echo "--- NF_SHIP_EE in builds/demo165/$f ---"
  echo "count_valued=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo165/$f 2>/dev/null | wc -l)"
  echo "count_bare=$(grep -o 'NF_SHIP_EE' builds/demo165/$f 2>/dev/null | wc -l)"
  echo "values:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo165/$f 2>/dev/null | sort | uniq -c
  echo "count_1717=$(grep -o 'NF_SHIP_EE:1717' builds/demo165/$f 2>/dev/null | wc -l)"
done
echo "===4 DELTA FOOTPRINT demo165 vs demo164==="
echo "--- locations ---"
ls -d builds/demo164 builds/demo165 2>&1
ls -d ~/nf-ship-ee1717/builds/demo164 ~/nf-repo/builds/demo164 2>&1
if [ -d builds/demo164 ]; then D164=builds/demo164; echo "D164_SOURCE=same_worktree builds/demo164";
elif [ -d ~/nf-ship-ee1717/builds/demo164 ]; then D164=$HOME/nf-ship-ee1717/builds/demo164; echo "D164_SOURCE=ship_worktree ~/nf-ship-ee1717/builds/demo164 (same-worktree demo164 ABSENT)";
else echo "D164_SOURCE=NONE_FOUND"; D164=""; fi
echo "D164=$D164"
if [ -n "$D164" ]; then
  echo "--- diff -rq raw ---"
  diff -rq "$D164" builds/demo165 2>&1 | head -300; echo "diff_rq_raw_done"
  echo "diff_rq_count_all=$(diff -rq "$D164" builds/demo165 2>&1 | wc -l)"
  echo "--- diff -rq filtered: exclude assets snapshot header ---"
  diff -rq "$D164" builds/demo165 2>&1 | grep -v 'assets/1717'; echo "filtered_done"
  echo "--- assets/1717 detail if present ---"
  ls builds/demo165/assets/1717 2>&1 | head -20
  if [ -d "$D164/assets/1717" ] && [ -d builds/demo165/assets/1717 ]; then diff -rq "$D164/assets/1717" builds/demo165/assets/1717 2>&1 | head -100; fi
  echo "--- per-file cmp ---"
  for f in world.js game3.js test3.mjs index.html _built_module3.mjs lite.html build3.py page3.html; do
    if [ -f "$D164/$f" ] && [ -f "builds/demo165/$f" ]; then
      if cmp -s "$D164/$f" "builds/demo165/$f"; then ident=IDENTICAL; else ident=DIFFER; fi
      echo "file $f $ident sha164=$(sha256sum "$D164/$f" | cut -d' ' -f1) sha165=$(sha256sum "builds/demo165/$f" | cut -d' ' -f1) size164=$(stat -c %s "$D164/$f") size165=$(stat -c %s "builds/demo165/$f")"
    else
      echo "file $f MISSING164=$([ -f "$D164/$f" ] && echo no || echo yes) MISSING165=$([ -f "builds/demo165/$f" ] && echo no || echo yes)"
    fi
  done
  echo "--- top-level file lists ---"
  echo "demo164_files:"; ls "$D164" 2>&1
  echo "demo165_files:"; ls builds/demo165 2>&1
fi
echo "===5 REBASE-NEEDED SCAN across 4 worktrees top-level *.md==="
TOTAL=0
for d in ~/nf-repo ~/nf-ship-ee1717 ~/nf-consumer-ee1715 ~/nf-build-ee1721; do
  echo "--- scan $d ---"
  if [ -d "$d" ]; then
    cd "$d" || continue
    echo "pwd=$(pwd) head=$(git rev-parse HEAD 2>&1)"
    ls *.md 2>&1 | head -40
    echo "files_with_match:"; grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_l_exit=$?"
    c=$(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l); echo "rebase_needed_count_in_dir=$c"
    TOTAL=$((TOTAL + c))
    grep -h "REBASE-NEEDED" *.md 2>/dev/null | head -20; echo "grep_h_done"
  else
    echo "DIR_ABSENT $d"
  fi
done
echo "rebase_needed_total=$TOTAL"
echo "expected_rebase_needed=0"
echo "===6 REBASE BYTE VERDICT inputs==="
cd ~/nf-build-ee1721 || exit 9
echo "build_base_expected=$EXPECTED_BASE"
echo "worktree_HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_now=$(git rev-parse origin/exo 2>&1)"
echo "merge_base_head_origin=$(git merge-base HEAD origin/exo 2>&1)"
echo "rev_list_HEAD_to_origin=$(git rev-list --count HEAD..origin/exo 2>&1)"
echo "rev_list_origin_to_HEAD=$(git rev-list --count origin/exo..HEAD 2>&1)"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ] && [ "$(git rev-parse HEAD 2>&1)" = "$EXPECTED_BASE" ]; then echo "VERDICT=REBASE_NOOP origin_exo==HEAD==build_base; rebase would move zero bytes; no test re-run required"; else echo "VERDICT=EXO_MOVED_OR_HEAD_DIFFERS rebase assessment required - STOP per brief, do not rebase"; fi
echo "===TIME EE END==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===DONE==="
