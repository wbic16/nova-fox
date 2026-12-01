#!/bin/bash
set -u
EXPECTED_EXO=4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c
EXPECTED_HEAD=85e533267e42318ea61d6921a6ad9b4902ab02dd
echo "== hub clock / EE =="
echo "hub date: $(date)"
echo "hub date -u: $(date -u)"
NOW=$(date +%s)
echo "unix_now: $NOW"
EE=$(( (NOW - 1795327200) / 420 + 1 ))
echo "EE_computed: $EE"
echo "== worktree ~/nf-build-ee1783 (pre-fetch) =="
cd ~/nf-build-ee1783 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1783-bouncer"
HEAD_BEFORE=$(git rev-parse HEAD)
echo "HEAD_before_fetch: $HEAD_BEFORE"
echo "expected HEAD: $EXPECTED_HEAD"
ORIGIN_EXO_BEFORE=$(git rev-parse origin/exo 2>/dev/null || echo MISSING)
echo "origin/exo_before_fetch: $ORIGIN_EXO_BEFORE"
echo "expected exo/base: $EXPECTED_EXO"
echo "== git fetch origin =="
git fetch origin
FETCH_EXIT=$?
echo "fetch_exit_code: $FETCH_EXIT"
HEAD_AFTER=$(git rev-parse HEAD)
echo "HEAD_after_fetch: $HEAD_AFTER"
ORIGIN_EXO_AFTER=$(git rev-parse origin/exo 2>/dev/null || echo MISSING)
echo "origin/exo_after_fetch: $ORIGIN_EXO_AFTER"
echo "parent of HEAD: $(git rev-parse HEAD^ 2>/dev/null || echo ERROR)"
echo "expected parent/base: $EXPECTED_EXO"
echo "== ls-remote =="
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "ls-remote origin ee1783-bouncer:"
git ls-remote origin ee1783-bouncer
echo "expected exo: $EXPECTED_EXO"
if [ "$ORIGIN_EXO_AFTER" = "$EXPECTED_EXO" ]; then echo "EXO_MOVED=NO"; else echo "EXO_MOVED=YES"; fi
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "status lines: $(git status --porcelain | wc -l)"
echo "== merge-base / rev-list =="
echo "merge-base HEAD origin/exo: $(git merge-base HEAD origin/exo 2>/dev/null || echo ERROR)"
echo "rev-list HEAD..origin/exo count: $(git rev-list --count HEAD..origin/exo 2>/dev/null || echo ERROR)"
echo "rev-list origin/exo..HEAD count: $(git rev-list --count origin/exo..HEAD 2>/dev/null || echo ERROR)"
echo "rev-list HEAD..origin/exo:"
git rev-list HEAD..origin/exo 2>/dev/null | head -20
echo "rev-list origin/exo..HEAD:"
git rev-list origin/exo..HEAD 2>/dev/null | head -20
echo "== demo177 hashes with sizes =="
check() {
  f="$1"; exp="$2"
  if [ -f "builds/demo177/$f" ]; then
    act=$(sha256sum "builds/demo177/$f" | awk '{print $1}')
    sz=$(stat -c%s "builds/demo177/$f")
    if [ "$act" = "$exp" ]; then verdict=MATCH; else verdict=MISMATCH; fi
    echo "$f size=$sz sha256=$act expected=$exp $verdict"
  else
    echo "$f MISSING expected=$exp MISMATCH"
  fi
}
check index.html 72ed2e47fccb8542bd508b893e1ca828556f024203818680cef765c625a2606d
check lite.html 46a02d40863973f7789783627d73c4fbcb130217e3e2bed6dae2eee7a0ee9c27
check world.js 744ce1ce1242ec7ec06e79f21557cd814e18cbe7d6367641a512f4c8172ad8b8
check game3.js 56a4887d10dcc8286fadf46be4fd376c72ab93d77add6210f0cc04bddaffd853
check test3.mjs f9ba00b7891b9268c9e71417c39e3c05e13530057bb1cfd8626e4936d77945f3
check _built_module3.mjs 2b9475894d9056768dd935198e08c8b53c4c46cd020fcbb6f274a0f9ede13790
check build3.py 821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537
check page3.html d7174ac8a26d2889314fc6c8d7eba1bae90bdf0d3f91f809ba5baeb4ca4fe284
echo "== NF_SHIP_EE tokens in demo177 =="
for f in index.html lite.html game3.js; do
  echo "--- $f ---"
  echo "NF_SHIP_EE:1779 count in $f: $(grep -o 'NF_SHIP_EE:1779' builds/demo177/$f | wc -l)"
  echo "all NF_SHIP_EE tokens in $f:"
  grep -o 'NF_SHIP_EE:[0-9]*' builds/demo177/$f | sort | uniq -c || echo "none"
  echo "total NF_SHIP_EE occurrences in $f: $(grep -o 'NF_SHIP_EE' builds/demo177/$f | wc -l)"
done
echo "== REBASE-NEEDED count in ~/nf-repo top-level *.md =="
cd ~/nf-repo || exit 1
echo "files scanned:"
ls -1 ./*.md 2>/dev/null
echo "file count scanned: $(ls ./*.md 2>/dev/null | wc -l)"
echo "--- grep -c REBASE-NEEDED per file ---"
grep -c 'REBASE-NEEDED' ./*.md 2>/dev/null || true
echo "--- total occurrences (grep -h | wc -l) ---"
TOTAL=$(grep -h 'REBASE-NEEDED' ./*.md 2>/dev/null | wc -l)
echo "REBASE-NEEDED total occurrences: $TOTAL"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED in ~/nf-repo"
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "== delta footprint vs demo176 =="
B=~/nf-build-ee1783/builds/demo177
A=""
for cand in ~/nf-build-ee1783/builds/demo176 ~/nf-ship-ee1779/builds/demo176 ~/nf-repo/builds/demo176 ~/nf-ship-ee1779/demo176; do
  if [ -d "$cand" ]; then A="$cand"; break; fi
done
echo "demo176 source candidate used: ${A:-NONE}"
echo "demo177 tree: $B"
if [ -n "$A" ] && [ -d "$A" ]; then
  echo "--- diff -rq excluding assets ---"
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/" | head -60
  echo "--- non-assets diff count ---"
  echo "non-assets diff lines: $(diff -rq "$A" "$B" 2>/dev/null | grep -v 'assets/' | wc -l)"
  echo "--- assets diffs (informational) ---"
  diff -rq "$A" "$B" 2>/dev/null | grep "assets/" | head -20
  echo "assets diff lines: $(diff -rq "$A" "$B" 2>/dev/null | grep -c 'assets/')"
  echo "--- cmp checks ---"
  for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
  for f in world.js game3.js test3.mjs index.html lite.html _built_module3.mjs build3.py page3.html; do cmp -s "$A/$f" "$B/$f" && echo "$f IDENTICAL" || echo "$f differs"; done
else echo "demo176 source missing at all candidates"; fi
echo "== hub clock / EE (end) =="
NOW2=$(date +%s)
echo "unix_now_end: $NOW2"
echo "hub date end: $(date)"
echo "EE_computed_end: $(( (NOW2 - 1795327200) / 420 + 1 ))"
