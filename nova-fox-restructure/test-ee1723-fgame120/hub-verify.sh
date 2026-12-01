#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1721 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1721-fgame120"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: a3457289e092ec2af9f1935e0d7ea0e0c58fe026"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "== exo refs =="
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected: a3457289e092ec2af9f1935e0d7ea0e0c58fe026"
echo "== demo165 hashes =="
sha256sum builds/demo165/index.html builds/demo165/lite.html builds/demo165/_built_module3.mjs builds/demo165/world.js builds/demo165/game3.js builds/demo165/test3.mjs builds/demo165/build3.py builds/demo165/page3.html
echo "expected index: 29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2"
echo "index size: $(stat -c %s builds/demo165/index.html)"
echo "expected size: 6620842"
for f in index.html lite.html game3.js; do echo "NF_SHIP_EE:1717 count in $f: $(grep -o 'NF_SHIP_EE:1717' builds/demo165/$f | wc -l)"; echo "NF_SHIP_EE tokens in $f:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo165/$f | sort | uniq -c || true; done
echo "== REBASE-NEEDED in hub clones top-level md =="
for R in ~/nf-repo ~/nf-ship-ee1717 ~/nf-consumer-ee1715 ~/nf-build-ee1721; do
  if [ -d "$R" ]; then echo "--- $R ---"; grep -h "REBASE-NEEDED" "$R"/*.md 2>/dev/null | wc -l; grep -l "REBASE-NEEDED" "$R"/*.md 2>/dev/null || echo "no files with REBASE-NEEDED in $R"; else echo "$R absent"; fi
done
echo "== nf-repo pre-existing state =="
cd ~/nf-repo || exit 1
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- nf-repo status porcelain ---"
git status --porcelain | head -20
echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo165 2>/dev/null && echo "DEMO165_EXISTS_IN_NF_REPO" || echo "demo165 absent in nf-repo (expected pre-materialize)"
echo "== delta footprint vs demo164 =="
A=~/nf-ship-ee1717/builds/demo164; B=~/nf-build-ee1721/builds/demo165
if [ -d "$A" ]; then
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/1717" | head -40
  echo "--- assets/1717 diffs (regenerated snapshot, informational) ---"
  diff -rq "$A" "$B" 2>/dev/null | grep "assets/1717" | head -10
  echo "--- identical checks ---"
  for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
else echo "demo164 source missing at $A"; fi
