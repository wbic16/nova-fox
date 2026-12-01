#!/bin/bash
set -u
EXPECTED_EXO=07369836a7a2ccac2c01de9a1aa102662d1c3018
echo "== hub clock / EE =="
echo "hub date: $(date)"
echo "hub date -u: $(date -u)"
NOW=$(date +%s)
echo "unix_now: $NOW"
EE=$(( (NOW - 1795327200) / 420 + 1 ))
echo "EE_computed: $EE"
echo "== worktree ~/nf-build-ee1773 (pre-fetch) =="
cd ~/nf-build-ee1773 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1773-earflick"
HEAD_BEFORE=$(git rev-parse HEAD)
echo "HEAD_before_fetch: $HEAD_BEFORE"
echo "expected HEAD: $EXPECTED_EXO"
ORIGIN_EXO_BEFORE=$(git rev-parse origin/exo 2>/dev/null || echo MISSING)
echo "origin/exo_before_fetch: $ORIGIN_EXO_BEFORE"
echo "== git fetch origin =="
git fetch origin
echo "fetch_exit_code: $?"
HEAD_AFTER=$(git rev-parse HEAD)
echo "HEAD_after_fetch: $HEAD_AFTER"
ORIGIN_EXO_AFTER=$(git rev-parse origin/exo 2>/dev/null || echo MISSING)
echo "origin/exo_after_fetch: $ORIGIN_EXO_AFTER"
echo "== ls-remote =="
echo "ls-remote origin exo:"
git ls-remote origin exo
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
echo "== demo175 hashes with sizes =="
check() {
  f="$1"; exp="$2"
  if [ -f "builds/demo175/$f" ]; then
    act=$(sha256sum "builds/demo175/$f" | awk '{print $1}')
    sz=$(stat -c%s "builds/demo175/$f")
    if [ "$act" = "$exp" ]; then verdict=MATCH; else verdict=MISMATCH; fi
    echo "$f size=$sz sha256=$act expected=$exp $verdict"
  else
    echo "$f MISSING expected=$exp MISMATCH"
  fi
}
check index.html 4b3cd43d1f0f22f7d4f5ed3a4b0963ab8fc754c168b6d8ff1b7dd56894978053
check lite.html 1ce2670ad73892565addfb0370c1f5d388579c0b0ac3090eb989070f00ed9f46
check game3.js 4d037d1c09e4b2c1665828985202762d41ac650a35910f47571a094c71231af6
check test3.mjs 5f9f09fbd5f92c0970483fa2ccda38770c55885c1db0fb6850e194014c7d1926
check world.js 5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25
check _built_module3.mjs b019a6698591189ac7af3b31ded25d97f25ea0b08917dd39a5057dd771ae6a1c
echo "== NF_SHIP_EE tokens in demo175 =="
for f in index.html lite.html game3.js; do
  echo "--- $f ---"
  echo "NF_SHIP_EE:1768 count in $f: $(grep -o 'NF_SHIP_EE:1768' builds/demo175/$f | wc -l)"
  echo "all NF_SHIP_EE tokens in $f:"
  grep -o 'NF_SHIP_EE:[0-9]*' builds/demo175/$f | sort | uniq -c || echo "none"
  echo "total NF_SHIP_EE occurrences in $f: $(grep -o 'NF_SHIP_EE' builds/demo175/$f | wc -l)"
done
echo "== REBASE-NEEDED count in ~/nf-repo top-level *.md =="
cd ~/nf-repo || exit 1
echo "files scanned:"
ls -1 ./*.md 2>/dev/null
echo "file count scanned: $(ls ./*.md 2>/dev/null | wc -l)"
echo "--- grep -c REBASE-NEEDED per file ---"
grep -c 'REBASE-NEEDED' ./*.md 2>/dev/null || true
echo "--- total occurrences (grep -h | wc -l, prior-tick pattern) ---"
TOTAL=$(grep -h 'REBASE-NEEDED' ./*.md 2>/dev/null | wc -l)
echo "REBASE-NEEDED total occurrences: $TOTAL"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED in ~/nf-repo"
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "== delta footprint vs demo174 =="
A=~/nf-ship-ee1768/builds/demo174; B=~/nf-build-ee1773/builds/demo175
if [ -d "$A" ]; then
  echo "--- diff -rq excluding assets ---"
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/" | head -40
  echo "--- diff -rq excluding assets exit/count ---"
  echo "non-assets diff lines: $(diff -rq "$A" "$B" 2>/dev/null | grep -v 'assets/' | wc -l)"
  echo "--- assets diffs (informational) ---"
  diff -rq "$A" "$B" 2>/dev/null | grep "assets/" | head -20
  echo "assets diff lines: $(diff -rq "$A" "$B" 2>/dev/null | grep -c 'assets/')"
  echo "--- identical checks (cmp) ---"
  for f in world.js build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
  for f in game3.js test3.mjs index.html lite.html _built_module3.mjs; do cmp -s "$A/$f" "$B/$f" && echo "$f IDENTICAL" || echo "$f differs"; done
else echo "demo174 source missing at $A"; fi
echo "== hub clock / EE (end) =="
NOW2=$(date +%s)
echo "unix_now_end: $NOW2"
echo "hub date end: $(date)"
echo "EE_computed_end: $(( (NOW2 - 1795327200) / 420 + 1 ))"
