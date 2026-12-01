#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1761 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1761-prince-mesa-redesign"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: dc65ba3e7a759bc075a5ce98ba961e4d45a6f010"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "== exo refs =="
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected exo: bba1e5648515553d92170dc7d25e570f029c284a"
echo "ls-remote origin ee1761-prince-mesa-redesign:"
git ls-remote origin ee1761-prince-mesa-redesign
echo "expected branch commit: dc65ba3e7a759bc075a5ce98ba961e4d45a6f010"
echo "== demo173 hashes =="
sha256sum builds/demo173/index.html builds/demo173/lite.html builds/demo173/_built_module3.mjs builds/demo173/world.js builds/demo173/game3.js builds/demo173/test3.mjs builds/demo173/build3.py builds/demo173/page3.html
echo "expected index: ba3e5cce7a82918efbbb0bdf5d1e08543351b910b46325751c0a2c7eb01c0377"
echo "expected built_module: d3229b34d2589cd15c5f525395d96cb0b9830d5ba1442bcf695039a5966babf0"
echo "expected lite: 724bbf168c67539d20feeaf3788af4cccf842ae49d45e428fa35c7a5547c0a7e"
echo "expected world: 5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25"
echo "expected game3: e461800ae835588b4dc37f4a3c3ea53776cc38a24597d64fba9f74037d3946a5"
echo "expected test3: ddc985b6efc65b0d30feb4146a4115bba05cac7425b79bea31c017982eb1dd67"
echo "index size: $(stat -c %s builds/demo173/index.html)"
echo "expected size per build RESULT: 6662368"
for f in index.html lite.html game3.js; do echo "NF_SHIP_EE:1757 count in $f: $(grep -o 'NF_SHIP_EE:1757' builds/demo173/$f | wc -l)"; echo "NF_SHIP_EE tokens in $f:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo173/$f | sort | uniq -c || true; done
echo "== REBASE-NEEDED count in ~/nf-repo top-level *.md =="
cd ~/nf-repo || exit 1
echo "nf-repo REBASE-NEEDED occurrences: $(grep -h 'REBASE-NEEDED' ./*.md 2>/dev/null | wc -l)"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED in ~/nf-repo"
echo "== nf-repo pre-existing state =="
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- nf-repo status porcelain ---"
git status --porcelain | head -20
echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo173 2>/dev/null && echo "DEMO173_EXISTS_IN_NF_REPO" || echo "demo173 absent in nf-repo (expected pre-materialize)"
echo "== delta footprint vs demo172 =="
A=~/nf-ship-ee1757/builds/demo172; B=~/nf-build-ee1761/builds/demo173
if [ -d "$A" ]; then
  sha256sum "$A/world.js" "$A/test3.mjs" "$A/build3.py" "$A/page3.html" "$A/game3.js" "$A/index.html"
  echo "--- diff -rq excluding assets ---"
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/" | head -40
  echo "--- assets diffs (informational) ---"
  diff -rq "$A" "$B" 2>/dev/null | grep "assets/" | head -10
  echo "--- identical checks ---"
  for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
  for f in world.js game3.js test3.mjs index.html lite.html _built_module3.mjs; do cmp -s "$A/$f" "$B/$f" && echo "$f IDENTICAL (unexpected if changed)" || echo "$f differs (expected for changed/regenerated)"; done
else echo "demo172 source missing at $A"; fi
