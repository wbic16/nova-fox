#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1783 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1783-bouncer"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: 85e533267e42318ea61d6921a6ad9b4902ab02dd"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "status lines: $(git status --porcelain | wc -l)"
echo "== remote branch =="
git ls-remote origin ee1783-bouncer
echo "expected ls-remote ee1783-bouncer: 85e533267e42318ea61d6921a6ad9b4902ab02dd"
echo "== exo refs =="
git fetch origin exo 2>&1 | tail -2
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected exo: 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c"
echo "== demo177 hashes =="
sha256sum builds/demo177/index.html builds/demo177/lite.html builds/demo177/world.js builds/demo177/game3.js builds/demo177/test3.mjs builds/demo177/build3.py builds/demo177/page3.html builds/demo177/_built_module3.mjs
echo "expected index: 72ed2e47fccb8542bd508b893e1ca828556f024203818680cef765c625a2606d"
echo "expected lite: 46a02d40863973f7789783627d73c4fbcb130217e3e2bed6dae2eee7a0ee9c27"
echo "expected world: 744ce1ce1242ec7ec06e79f21557cd814e18cbe7d6367641a512f4c8172ad8b8"
echo "expected game3: 56a4887d10dcc8286fadf46be4fd376c72ab93d77add6210f0cc04bddaffd853"
echo "expected test3: f9ba00b7891b9268c9e71417c39e3c05e13530057bb1cfd8626e4936d77945f3"
for f in index.html lite.html game3.js _built_module3.mjs; do echo "NF_SHIP_EE:1779 count in $f: $(grep -o 'NF_SHIP_EE:1779' builds/demo177/$f | wc -l)"; echo "NF_SHIP_EE tokens in $f:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo177/$f | sort | uniq -c || true; done
echo "== REBASE-NEEDED count in ~/nf-repo top-level *.md =="
cd ~/nf-repo || exit 1
echo "nf-repo REBASE-NEEDED occurrences: $(grep -h 'REBASE-NEEDED' ./*.md 2>/dev/null | wc -l)"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED in ~/nf-repo"
echo "== nf-repo pre-existing state =="
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- nf-repo status porcelain ---"
git status --porcelain | head -20
echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo177 2>/dev/null && echo "DEMO177_EXISTS_IN_NF_REPO" || echo "demo177 absent in nf-repo (expected pre-materialize)"
echo "== delta footprint vs demo176 (same worktree) =="
A=~/nf-build-ee1783/builds/demo176; B=~/nf-build-ee1783/builds/demo177
if [ -d "$A" ]; then
  sha256sum "$A/world.js" "$A/test3.mjs" "$A/build3.py" "$A/page3.html" "$A/game3.js" "$A/index.html" "$A/lite.html"
  echo "--- diff -rq excluding assets ---"
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/" | head -40
  echo "--- assets diffs (informational) ---"
  diff -rq "$A" "$B" 2>/dev/null | grep "assets/" | head -10
  echo "--- identical checks ---"
  for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
  for f in world.js game3.js test3.mjs index.html lite.html _built_module3.mjs; do cmp -s "$A/$f" "$B/$f" && echo "$f IDENTICAL (unexpected if changed)" || echo "$f differs (expected for changed/regenerated)"; done
else echo "demo176 source missing at $A"; fi
