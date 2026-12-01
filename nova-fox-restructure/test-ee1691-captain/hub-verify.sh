#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1690 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1690-captain"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: 7a64ec35f50cedcd3a82d8d19df133babc748cfa"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "== exo refs =="
echo "origin/exo (fetch head ref): $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected: 7a64ec35f50cedcd3a82d8d19df133babc748cfa"
echo "== demo159 index =="
sha256sum builds/demo159/index.html builds/demo159/lite.html builds/demo159/_built_module3.mjs builds/demo159/world.js builds/demo159/game3.js builds/demo159/test3.mjs
echo "expected index: 12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594"
for f in index.html lite.html game3.js; do echo "NF_SHIP_EE:1685 count in $f: $(grep -o 'NF_SHIP_EE:1685' builds/demo159/$f | wc -l)"; echo "NF_SHIP_EE tokens in $f:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo159/$f | sort | uniq -c || true; done
echo "== REBASE-NEEDED in nf-repo top-level md =="
cd ~/nf-repo || exit 1
echo "nf-repo HEAD: $(git rev-parse HEAD)"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED"
echo "REBASE-NEEDED count: $(grep -h "REBASE-NEEDED" ./*.md 2>/dev/null | wc -l)"
echo "expected: 0"
echo "--- nf-repo status porcelain ---"
git status --porcelain | head -20
echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo159 2>/dev/null && echo "DEMO159_EXISTS_IN_NF_REPO" || echo "demo159 absent in nf-repo (expected pre-materialize)"
echo "== delta footprint vs demo158 =="
A=~/nf-ship-ee1685/builds/demo158; B=~/nf-build-ee1690/builds/demo159
if [ -d "$A" ]; then
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/1685" | head -40
  echo "--- identical checks ---"
  for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
else echo "demo158 source missing at $A"; fi
