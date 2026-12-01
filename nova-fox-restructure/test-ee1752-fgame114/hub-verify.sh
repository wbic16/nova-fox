#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1747 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1747-fgame114-guardian-wall"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: 0689864350cb77e0b8b53c953e97fcb8379b0c10"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "== exo refs =="
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected exo: bc23c7f4084f6b8337b18ef0a492a20492f23f92"
echo "ls-remote origin ee1747-fgame114-guardian-wall:"
git ls-remote origin ee1747-fgame114-guardian-wall
echo "expected branch commit: 0689864350cb77e0b8b53c953e97fcb8379b0c10"
echo "== demo171 hashes =="
sha256sum builds/demo171/index.html builds/demo171/lite.html builds/demo171/_built_module3.mjs builds/demo171/world.js builds/demo171/game3.js builds/demo171/test3.mjs builds/demo171/build3.py builds/demo171/page3.html
echo "expected index: a7aacda78466a25ef57e7f3ddd18efb3f393d9ac82effbcc89cb667880134fba"
echo "expected world: 9a56c614944a0773bb0a038be1add64b0701bc4e32248c6772d7723502c8fbf9"
echo "expected test3: 147405837dda7c76cc9e37a44d84f29c985ae231de31e45d34e0d13fc50d2d7d"
echo "index size: $(stat -c %s builds/demo171/index.html)"
echo "expected size per build RESULT: 6641655"
for f in index.html lite.html; do echo "NF_SHIP_EE:1743 count in $f: $(grep -o 'NF_SHIP_EE:1743' builds/demo171/$f | wc -l)"; echo "NF_SHIP_EE tokens in $f:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo171/$f | sort | uniq -c || true; done
echo "== REBASE-NEEDED count in ~/nf-repo top-level *.md =="
cd ~/nf-repo || exit 1
echo "nf-repo REBASE-NEEDED occurrences: $(grep -h 'REBASE-NEEDED' ./*.md 2>/dev/null | wc -l)"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED in ~/nf-repo"
echo "--- also check other clones for context ---"
for R in ~/nf-build-ee1747 ~/nf-ship-ee1743; do
  if [ -d "$R" ]; then echo "--- $R --- count: $(grep -h 'REBASE-NEEDED' "$R"/*.md 2>/dev/null | wc -l)"; else echo "$R absent"; fi
done
echo "== nf-repo pre-existing state =="
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- nf-repo status porcelain ---"
git status --porcelain | head -20
echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo171 2>/dev/null && echo "DEMO171_EXISTS_IN_NF_REPO" || echo "demo171 absent in nf-repo (expected pre-materialize)"
echo "== delta footprint vs demo170 =="
A=~/nf-ship-ee1743/builds/demo170; B=~/nf-build-ee1747/builds/demo171
if [ -d "$A" ]; then
  sha256sum "$A/world.js" "$A/test3.mjs" "$A/build3.py" "$A/page3.html" "$A/game3.js" "$A/index.html"
  echo "--- diff -rq excluding assets ---"
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/" | head -40
  echo "--- assets diffs (informational) ---"
  diff -rq "$A" "$B" 2>/dev/null | grep "assets/" | head -10
  echo "--- identical checks ---"
  for f in build3.py page3.html game3.js; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
  for f in world.js test3.mjs index.html lite.html _built_module3.mjs; do cmp -s "$A/$f" "$B/$f" && echo "$f IDENTICAL (unexpected if changed)" || echo "$f differs (expected for changed/regenerated)"; done
else echo "demo170 source missing at $A"; fi
