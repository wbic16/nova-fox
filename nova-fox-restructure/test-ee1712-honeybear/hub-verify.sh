#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1710 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1710-honeybear"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: 9df44ecd720a8c34889b5d2a40f099b89de9aa13"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "== exo refs =="
echo "origin/exo (fetch head ref): $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected: 9df44ecd720a8c34889b5d2a40f099b89de9aa13"
echo "== demo163 index =="
sha256sum builds/demo163/index.html builds/demo163/lite.html builds/demo163/_built_module3.mjs builds/demo163/world.js builds/demo163/game3.js builds/demo163/test3.mjs
echo "expected index: 02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd"
for f in index.html lite.html game3.js; do echo "NF_SHIP_EE:1705 count in $f: $(grep -o 'NF_SHIP_EE:1705' builds/demo163/$f | wc -l)"; echo "NF_SHIP_EE tokens in $f:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo163/$f | sort | uniq -c || true; done
echo "== REBASE-NEEDED in nf-repo top-level md =="
cd ~/nf-repo || exit 1
echo "nf-repo HEAD: $(git rev-parse HEAD)"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED"
echo "REBASE-NEEDED count: $(grep -h "REBASE-NEEDED" ./*.md 2>/dev/null | wc -l)"
echo "expected: 0"
echo "--- nf-repo status porcelain ---"
git status --porcelain | head -20
echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo163 2>/dev/null && echo "DEMO163_EXISTS_IN_NF_REPO" || echo "demo163 absent in nf-repo (expected pre-materialize)"
echo "== delta footprint vs demo162 =="
A=~/nf-ship-ee1705/builds/demo162; B=~/nf-build-ee1710/builds/demo163
if [ -d "$A" ]; then
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/1705" | head -40
  echo "--- identical checks ---"
  for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
else echo "demo162 source missing at $A"; fi
echo "index size: $(stat -c %s builds/demo163/index.html 2>/dev/null || stat -c %s ~/nf-build-ee1710/builds/demo163/index.html)"
echo "expected size: 6618076"
