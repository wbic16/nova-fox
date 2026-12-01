#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1773 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1773-earflick"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: 07369836a7a2ccac2c01de9a1aa102662d1c3018"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "status lines: $(git status --porcelain | wc -l)"
echo "== exo refs =="
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected exo: 07369836a7a2ccac2c01de9a1aa102662d1c3018"
echo "== demo175 hashes =="
sha256sum builds/demo175/index.html builds/demo175/lite.html builds/demo175/game3.js builds/demo175/test3.mjs builds/demo175/world.js builds/demo175/build3.py builds/demo175/page3.html builds/demo175/_built_module3.mjs
echo "expected index: 4b3cd43d1f0f22f7d4f5ed3a4b0963ab8fc754c168b6d8ff1b7dd56894978053"
echo "expected lite: 1ce2670ad73892565addfb0370c1f5d388579c0b0ac3090eb989070f00ed9f46"
echo "expected game3: 4d037d1c09e4b2c1665828985202762d41ac650a35910f47571a094c71231af6"
echo "expected test3: 5f9f09fbd5f92c0970483fa2ccda38770c55885c1db0fb6850e194014c7d1926"
for f in index.html lite.html game3.js; do echo "NF_SHIP_EE:1768 count in $f: $(grep -o 'NF_SHIP_EE:1768' builds/demo175/$f | wc -l)"; echo "NF_SHIP_EE tokens in $f:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo175/$f | sort | uniq -c || true; done
echo "== REBASE-NEEDED count in ~/nf-repo top-level *.md =="
cd ~/nf-repo || exit 1
echo "nf-repo REBASE-NEEDED occurrences: $(grep -h 'REBASE-NEEDED' ./*.md 2>/dev/null | wc -l)"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED in ~/nf-repo"
echo "== nf-repo pre-existing state =="
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- nf-repo status porcelain ---"
git status --porcelain | head -20
echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo175 2>/dev/null && echo "DEMO175_EXISTS_IN_NF_REPO" || echo "demo175 absent in nf-repo (expected pre-materialize)"
echo "== delta footprint vs demo174 =="
A=~/nf-ship-ee1768/builds/demo174; B=~/nf-build-ee1773/builds/demo175
if [ -d "$A" ]; then
  sha256sum "$A/world.js" "$A/test3.mjs" "$A/build3.py" "$A/page3.html" "$A/game3.js" "$A/index.html"
  echo "--- diff -rq excluding assets ---"
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/" | head -40
  echo "--- assets diffs (informational) ---"
  diff -rq "$A" "$B" 2>/dev/null | grep "assets/" | head -10
  echo "--- identical checks ---"
  for f in world.js build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
  for f in game3.js test3.mjs index.html lite.html _built_module3.mjs; do cmp -s "$A/$f" "$B/$f" && echo "$f IDENTICAL (unexpected if changed)" || echo "$f differs (expected for changed/regenerated)"; done
else echo "demo174 source missing at $A"; fi
