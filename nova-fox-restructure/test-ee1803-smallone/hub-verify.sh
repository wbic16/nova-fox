#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1797 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1797-smallone"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: 827077b65a0c818acaa66e141f5642e12c0f0752"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "status lines: $(git status --porcelain | wc -l)"
echo "== remote branch =="
git ls-remote origin ee1797-smallone
echo "expected ls-remote ee1797-smallone: 827077b65a0c818acaa66e141f5642e12c0f0752"
echo "== exo refs =="
git fetch origin exo 2>&1 | tail -2
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected exo: e3e9c39227dff607d647d8ead59eddb3ef031f08"
echo "== demo179 hashes =="
sha256sum builds/demo179/index.html builds/demo179/lite.html builds/demo179/world.js builds/demo179/game3.js builds/demo179/test3.mjs builds/demo179/build3.py builds/demo179/page3.html builds/demo179/_built_module3.mjs
echo "expected index: 884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63"
echo "expected lite: e98a48b282522376c0f6cbc8aecb07fb22b3c869c048c80ba8d797bc58a3cb77"
echo "expected world: 64dc3b77581966a822a121c24a0e468ddd464195a482de0330bdb0ac00829f56"
echo "expected game3: 58bdf83c5513e6f3004154a3a0015fbbd1d7569e5a30b642a6c266af185099c5"
echo "expected test3: dabfc0832c645767a0cd0a0ec600f12740844b15711bcc157ba83c8f2dd325"
for f in index.html lite.html game3.js _built_module3.mjs; do echo "NF_SHIP_EE:1792 count in $f: $(grep -o 'NF_SHIP_EE:1792' builds/demo179/$f | wc -l)"; echo "NF_SHIP_EE tokens in $f:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo179/$f | sort | uniq -c || true; done
echo "== REBASE-NEEDED count in ~/nf-repo top-level *.md =="
cd ~/nf-repo || exit 1
echo "nf-repo REBASE-NEEDED occurrences: $(grep -h 'REBASE-NEEDED' ./*.md 2>/dev/null | wc -l)"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED in ~/nf-repo"
echo "== nf-repo pre-existing state =="
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- nf-repo status porcelain ---"
git status --porcelain | head -20
echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo179 2>/dev/null && echo "DEMO177_EXISTS_IN_NF_REPO" || echo "demo179 absent in nf-repo (expected pre-materialize)"
echo "== delta footprint vs demo178 (same worktree) =="
A=~/nf-build-ee1797/builds/demo178; B=~/nf-build-ee1797/builds/demo179
if [ -d "$A" ]; then
  sha256sum "$A/world.js" "$A/test3.mjs" "$A/build3.py" "$A/page3.html" "$A/game3.js" "$A/index.html" "$A/lite.html"
  echo "--- diff -rq excluding assets ---"
  diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/" | head -40
  echo "--- assets diffs (informational) ---"
  diff -rq "$A" "$B" 2>/dev/null | grep "assets/" | head -10
  echo "--- identical checks ---"
  for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical" || echo "$f DIFFERS"; done
  for f in world.js game3.js test3.mjs index.html lite.html _built_module3.mjs; do cmp -s "$A/$f" "$B/$f" && echo "$f IDENTICAL (unexpected if changed)" || echo "$f differs (expected for changed/regenerated)"; done
else echo "demo178 source missing at $A"; fi
