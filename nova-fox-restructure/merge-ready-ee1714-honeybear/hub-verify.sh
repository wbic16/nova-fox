#!/bin/bash
set +e
EXPECTED_BASE=9df44ecd720a8c34889b5d2a40f099b89de9aa13
EXPECTED_SHA=02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd
echo "===TIME EE START==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "hostname=$(hostname) whoami=$(whoami) pwd=$(pwd)"
echo "===1 FETCH / EXO HEAD in ~/nf-build-ee1710==="
cd ~/nf-build-ee1710 || { echo "CD_FAIL nf-build-ee1710"; exit 9; }
echo "worktree_pwd=$(pwd)"
echo "branch=$(git rev-parse --abbrev-ref HEAD 2>&1)"
echo "head_before_fetch=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_before_fetch=$(git rev-parse origin/exo 2>&1)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo_after_fetch=$(git rev-parse origin/exo 2>&1)"
echo "lsremote_exo:"
git ls-remote origin exo 2>&1; echo "lsremote_exit=$?"
echo "expected_base=$EXPECTED_BASE"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ]; then echo "EXO_MOVED=NO origin_exo_equals_expected_base"; else echo "EXO_MOVED=YES origin_exo_differs_from_expected_base"; fi
echo "head_after_fetch=$(git rev-parse HEAD 2>&1)"
git log --oneline -5 2>&1; echo "log_exit=$?"
echo "origin_log:"
git log --oneline -5 origin/exo 2>&1
echo "===2 GIT STATUS in ~/nf-build-ee1710==="
git status 2>&1
echo "--- porcelain ---"
git status --porcelain 2>&1; echo "status_porcelain_exit=$?"
echo "porcelain_count=$(git status --porcelain 2>&1 | wc -l)"
echo "porcelain_tracked=$(git status --porcelain --untracked-files=no 2>&1 | wc -l)"
echo "worktree_HEAD=$(git rev-parse HEAD 2>&1)"
echo "expected_status_only=?? builds/demo163/"
echo "===3 DEMO163 SHA256 + NF_SHIP_EE COUNTS==="
ls -ld builds/demo163 2>&1
ls -l builds/demo163/index.html builds/demo163/lite.html builds/demo163/game3.js 2>&1
echo "index_sha=$(sha256sum builds/demo163/index.html 2>&1 | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo163/index.html 2>&1)"
echo "expected_index_sha=$EXPECTED_SHA"
if [ "$(sha256sum builds/demo163/index.html 2>/dev/null | cut -d' ' -f1)" = "$EXPECTED_SHA" ]; then echo "SHA_MATCH=YES"; else echo "SHA_MATCH=NO"; fi
sha256sum builds/demo163/index.html builds/demo163/lite.html builds/demo163/game3.js builds/demo163/world.js builds/demo163/test3.mjs builds/demo163/_built_module3.mjs builds/demo163/build3.py builds/demo163/page3.html 2>&1
for f in index.html lite.html game3.js; do
  echo "--- NF_SHIP_EE in builds/demo163/$f ---"
  echo "count_valued_$(echo $f)=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo163/$f 2>/dev/null | wc -l)"
  echo "count_bare_$(echo $f)=$(grep -o 'NF_SHIP_EE' builds/demo163/$f 2>/dev/null | wc -l)"
  echo "values_$(echo $f):"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo163/$f 2>/dev/null | sort | uniq -c
  echo "count_1705_$(echo $f)=$(grep -o 'NF_SHIP_EE:1705' builds/demo163/$f 2>/dev/null | wc -l)"
done
echo "===4 DELTA FOOTPRINT demo163 vs demo162==="
echo "--- locations ---"
ls -d builds/demo162 builds/demo163 2>&1
ls -d ~/nf-ship-ee1705/builds/demo162 ~/nf-repo/builds/demo162 2>&1
if [ -d builds/demo162 ]; then D162=builds/demo162; echo "D162_SOURCE=same_worktree builds/demo162";
elif [ -d ~/nf-ship-ee1705/builds/demo162 ]; then D162=$HOME/nf-ship-ee1705/builds/demo162; echo "D162_SOURCE=ship_worktree ~/nf-ship-ee1705/builds/demo162 (same-worktree demo162 ABSENT)";
else echo "D162_SOURCE=NONE_FOUND"; D162=""; fi
echo "D162=$D162"
if [ -n "$D162" ]; then
  echo "--- diff -rq raw ---"
  diff -rq "$D162" builds/demo163 2>&1 | head -200; echo "diff_rq_raw_done"
  echo "diff_rq_count_all=$(diff -rq "$D162" builds/demo163 2>&1 | wc -l)"
  echo "--- diff -rq filtered: exclude assets snapshot ---"
  diff -rq "$D162" builds/demo163 2>&1 | grep -v '/assets/[0-9]' | grep -v 'assets/[0-9]'; echo "filtered_done"
  echo "--- per-file cmp ---"
  for f in world.js game3.js test3.mjs index.html _built_module3.mjs lite.html build3.py page3.html; do
    if [ -f "$D162/$f" ] && [ -f "builds/demo163/$f" ]; then
      if cmp -s "$D162/$f" "builds/demo163/$f"; then ident=IDENTICAL; else ident=DIFFER; fi
      echo "file $f $ident sha162=$(sha256sum "$D162/$f" | cut -d' ' -f1) sha163=$(sha256sum "builds/demo163/$f" | cut -d' ' -f1) size162=$(stat -c %s "$D162/$f") size163=$(stat -c %s "builds/demo163/$f")"
    else
      echo "file $f MISSING162=$([ -f "$D162/$f" ] && echo no || echo yes) MISSING163=$([ -f "builds/demo163/$f" ] && echo no || echo yes)"
    fi
  done
  echo "--- top-level file lists ---"
  echo "demo162_files:"; ls "$D162" 2>&1
  echo "demo163_files:"; ls builds/demo163 2>&1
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
cd ~/nf-build-ee1710 || exit 9
echo "build_base_expected=$EXPECTED_BASE"
echo "worktree_HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_now=$(git rev-parse origin/exo 2>&1)"
if [ "$(git rev-parse origin/exo 2>&1)" = "$EXPECTED_BASE" ] && [ "$(git rev-parse HEAD 2>&1)" = "$EXPECTED_BASE" ]; then echo "VERDICT=REBASE_NOOP origin_exo==HEAD==build_base; rebase would move zero bytes; no test re-run required"; else echo "VERDICT=EXO_MOVED_OR_HEAD_DIFFERS rebase assessment required - STOP per brief, do not rebase"; fi
echo "merge_base_head_origin=$(git merge-base HEAD origin/exo 2>&1)"
echo "rev_list_HEAD_to_origin=$(git rev-list --count HEAD..origin/exo 2>&1)"
echo "rev_list_origin_to_HEAD=$(git rev-list --count origin/exo..HEAD 2>&1)"
echo "===TIME EE END==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===DONE==="
