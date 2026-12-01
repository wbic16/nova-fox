#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1736 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1736-longears"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: 5c3baaac84bbd869dff27b20bd44b2e0b9c69062"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "== exo refs =="
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected: 5c3baaac84bbd869dff27b20bd44b2e0b9c69062"
echo "== demo169 hashes =="
sha256sum builds/demo169/index.html builds/demo169/lite.html builds/demo169/_built_module3.mjs builds/demo169/world.js builds/demo169/game3.js builds/demo169/test3.mjs builds/demo169/build3.py builds/demo169/page3.html
echo "expected index: 881b97575fbb174396cffc3077fc619b5dfbede3ef8439b5e285974988fec870"
echo "index size: $(stat -c %s builds/demo169/index.html)"
echo "expected size: 6637097"
for f in index.html lite.html game3.js; do echo "NF_SHIP_EE:1734 count in $f: $(grep -o 'NF_SHIP_EE:1734' builds/demo169/$f | wc -l)"; echo "NF_SHIP_EE tokens in $f:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo169/$f | sort | uniq -c || true; done
echo "== REBASE-NEEDED in hub clones top-level md =="
for R in ~/nf-repo ~/nf-ship-ee1734 ~/nf-consumer-ee1715 ~/nf-build-ee1736; do
  if [ -d "$R" ]; then echo "--- $R ---"; grep -h "REBASE-NEEDED" "$R"/*.md 2>/dev/null | wc -l; grep -l "REBASE-NEEDED" "$R"/*.md 2>/dev/null || echo "no files with REBASE-NEEDED in $R"; else echo "$R absent"; fi
done
echo "== nf-repo pre-existing state =="
cd ~/nf-repo || exit 1
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- nf-repo status porcelain ---"
git status --porcelain | head -20
echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo169 2>/dev/null && echo "DEMO169_EXISTS_IN_NF_REPO" || echo "demo169 absent in nf-repo (expected pre-materialize)"
echo "== delta footprint vs demo168 =="
A=~/nf-ship-ee1734/builds/demo168; B=~/nf-build-ee1736/builds/demo169
if [ -d "$A" ]; then
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/1734" | head -40
  echo "--- assets/1734 diffs (regenerated snapshot, informational) ---"
  diff -rq "$A" "$B" 2>/dev/null | grep "assets/1734" | head -10
  echo "--- identical checks ---"
  for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
else echo "demo168 source missing at $A"; fi
