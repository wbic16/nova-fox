#!/bin/bash
set +e
EXPECTED_PREV=7a64ec35f50cedcd3a82d8d19df133babc748cfa
EXPECTED_SHA=12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594
echo "===TIME EE START==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "hostname=$(hostname) whoami=$(whoami) pwd=$(pwd)"

echo "===1 FETCH / EXO HEAD in ~/nf-build-ee1690==="
cd ~/nf-build-ee1690 || { echo "CD_FAIL nf-build-ee1690"; exit 9; }
echo "worktree_pwd=$(pwd)"
echo "branch=$(git rev-parse --abbrev-ref HEAD 2>&1)"
echo "head_before_fetch=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_before_fetch=$(git rev-parse origin/exo 2>&1)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo_after_fetch=$(git rev-parse origin/exo 2>&1)"
echo "lsremote_exo:"
git ls-remote origin exo 2>&1; echo "lsremote_exit=$?"
echo "expected_prev=$EXPECTED_PREV"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_PREV" ]; then echo "EXO_MOVED=NO origin_exo_equals_expected_prev"; else echo "EXO_MOVED=YES origin_exo_differs_from_expected_prev"; fi
echo "head_after_fetch=$(git rev-parse HEAD 2>&1)"
git log --oneline -5 2>&1; echo "log_exit=$?"
echo "origin_log:"
git log --oneline -5 origin/exo 2>&1

echo "===2 GIT STATUS in ~/nf-build-ee1690==="
git status 2>&1
echo "--- porcelain ---"
git status --porcelain 2>&1; echo "status_porcelain_exit=$?"
echo "porcelain_count=$(git status --porcelain 2>&1 | wc -l)"
echo "porcelain_tracked=$(git status --porcelain --untracked-files=no 2>&1 | wc -l)"
echo "worktree_HEAD=$(git rev-parse HEAD 2>&1)"
echo "expected_status_only=?? builds/demo159/"

echo "===3 DEMO159 SHA256 + NF_SHIP_EE COUNTS==="
ls -ld builds/demo159 2>&1
ls -l builds/demo159/index.html builds/demo159/lite.html builds/demo159/game3.js 2>&1
echo "index_sha=$(sha256sum builds/demo159/index.html 2>&1 | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo159/index.html 2>&1)"
echo "expected_index_sha=$EXPECTED_SHA"
if [ "$(sha256sum builds/demo159/index.html 2>/dev/null | cut -d' ' -f1)" = "$EXPECTED_SHA" ]; then echo "SHA_MATCH=YES"; else echo "SHA_MATCH=NO"; fi
sha256sum builds/demo159/index.html builds/demo159/lite.html builds/demo159/game3.js builds/demo159/world.js builds/demo159/test3.mjs builds/demo159/_built_module3.mjs builds/demo159/build3.py builds/demo159/page3.html 2>&1
for f in index.html lite.html game3.js; do
  echo "--- NF_SHIP_EE in builds/demo159/$f ---"
  echo "count_colon_valued_$(echo $f)=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo159/$f 2>/dev/null | wc -l)"
  echo "count_bare_$(echo $f)=$(grep -o 'NF_SHIP_EE' builds/demo159/$f 2>/dev/null | wc -l)"
  echo "values_$(echo $f):"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo159/$f 2>/dev/null | sort | uniq -c
  echo "count_1685_$(echo $f)=$(grep -o 'NF_SHIP_EE:1685' builds/demo159/$f 2>/dev/null | wc -l)"
done

echo "===4 DELTA FOOTPRINT demo159 vs demo158==="
echo "--- locations ---"
ls -d builds/demo158 builds/demo159 2>&1
ls -d ~/nf-ship-ee1685/builds/demo158 ~/nf-repo/builds/demo158 2>&1
# Determine demo158 dir: prefer same-worktree, else ship worktree
if [ -d builds/demo158 ]; then D158=builds/demo158; echo "D158_SOURCE=same_worktree builds/demo158";
elif [ -d ~/nf-ship-ee1685/builds/demo158 ]; then D158=$HOME/nf-ship-ee1685/builds/demo158; echo "D158_SOURCE=ship_worktree ~/nf-ship-ee1685/builds/demo158 (same-worktree demo158 ABSENT)";
else echo "D158_SOURCE=NONE_FOUND"; D158=""; fi
echo "D158=$D158"
if [ -n "$D158" ]; then
  echo "--- diff -rq (excluding assets snapshot dirs) ---"
  # Full diff first, then filtered view excluding assets/[0-9]*/
  diff -rq "$D158" builds/demo159 2>&1 | head -200; echo "diff_rq_raw_done"
  echo "diff_rq_count_all=$(diff -rq "$D158" builds/demo159 2>&1 | wc -l)"
  echo "--- diff -rq filtered: exclude assets/[0-9] ---"
  diff -rq "$D158" builds/demo159 2>&1 | grep -v '/assets/[0-9]' | grep -v 'assets/[0-9]' ; echo "filtered_done"
  echo "--- per-file cmp ---"
  for f in world.js game3.js test3.mjs index.html _built_module3.mjs lite.html build3.py page3.html; do
    if [ -f "$D158/$f" ] && [ -f "builds/demo159/$f" ]; then
      if cmp -s "$D158/$f" "builds/demo159/$f"; then ident=IDENTICAL; else ident=DIFFER; fi
      echo "file $f $ident sha158=$(sha256sum "$D158/$f" | cut -d' ' -f1) sha159=$(sha256sum "builds/demo159/$f" | cut -d' ' -f1) size158=$(stat -c %s "$D158/$f") size159=$(stat -c %s "builds/demo159/$f")"
    else
      echo "file $f MISSING158=$([ -f "$D158/$f" ] && echo no || echo yes) MISSING159=$([ -f "builds/demo159/$f" ] && echo no || echo yes)"
    fi
  done
  echo "--- top-level file lists ---"
  echo "demo158_files:"; ls "$D158" 2>&1
  echo "demo159_files:"; ls builds/demo159 2>&1
fi

echo "===5 REBASE-NEEDED SCAN in ~/nf-repo top-level *.md==="
cd ~/nf-repo || { echo "CD_FAIL nf-repo"; exit 9; }
echo "nf_repo_pwd=$(pwd) head=$(git rev-parse HEAD 2>&1)"
ls *.md 2>&1 | head -40
echo "files_with_match:"; grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_l_exit=$?"
echo "rebase_needed_total=$(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l)"
grep -h "REBASE-NEEDED" *.md 2>/dev/null | head -20; echo "grep_h_done"
echo "expected_rebase_needed=0"

echo "===6 REBASE BYTE VERDICT inputs==="
cd ~/nf-build-ee1690 || exit 9
echo "build_base_expected=$EXPECTED_PREV"
echo "worktree_HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_now=$(git rev-parse origin/exo 2>&1)"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_PREV" ] && [ "$(git rev-parse HEAD 2>&1)" = "$EXPECTED_PREV" ]; then echo "VERDICT=REBASE_NOOP origin_exo==HEAD==build_base; rebase would move zero bytes of feature; no test re-run required"; else echo "VERDICT=EXO_MOVED_OR_HEAD_DIFFERS rebase assessment required - STOP per brief, do not rebase"; fi
echo "merge_base_head_origin=$(git merge-base HEAD origin/exo 2>&1)"
echo "rev_list_HEAD_to_origin=$(git rev-list --count HEAD..origin/exo 2>&1)"
echo "rev_list_origin_to_HEAD=$(git rev-list --count origin/exo..HEAD 2>&1)"

echo "===TIME EE END==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===DONE==="
