#!/bin/bash
set -u
BASE=e3e9c39227dff607d647d8ead59eddb3ef031f08
FEAT=827077b65a0c818acaa66e141f5642e12c0f0752
echo "== nf-repo fetch + exo head =="
cd ~/nf-repo || exit 1
echo "nf-repo HEAD before fetch: $(git rev-parse HEAD)"
echo "origin/exo before fetch: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
git fetch origin 2>&1 | tail -5
echo "origin/exo after fetch: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo:"
git ls-remote origin exo
echo "expected exo base: $BASE"
if [ "$(git rev-parse origin/exo 2>/dev/null)" = "$BASE" ]; then echo "EXO_MATCHES_BASE=yes"; else echo "EXO_MATCHES_BASE=no"; fi
echo "== REBASE-NEEDED count in ~/nf-repo top-level *.md =="
echo "files scanned:"
ls ./*.md 2>/dev/null
echo "REBASE-NEEDED occurrences: $(grep -h 'REBASE-NEEDED' ./*.md 2>/dev/null | wc -l)"
grep -l "REBASE-NEEDED" ./*.md 2>/dev/null || echo "no files with REBASE-NEEDED"
echo "== nf-build-ee1797 fetch + branch state =="
cd ~/nf-build-ee1797 || exit 1
git fetch origin 2>&1 | tail -5
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "expected branch: ee1797-smallone"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: $FEAT"
if [ "$(git rev-parse HEAD)" = "$FEAT" ]; then echo "HEAD_MATCHES=yes"; else echo "HEAD_MATCHES=no"; fi
echo "parent: $(git rev-parse HEAD^)"
echo "expected parent: $BASE"
if [ "$(git rev-parse HEAD^)" = "$BASE" ]; then echo "PARENT_MATCHES_BASE=yes"; else echo "PARENT_MATCHES_BASE=no"; fi
echo "origin/exo in build worktree after fetch: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
echo "ls-remote origin exo (from build worktree):"
git ls-remote origin exo
echo "ls-remote origin ee1797-smallone:"
git ls-remote origin ee1797-smallone
echo "expected ls-remote ee1797-smallone: $FEAT"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "status lines: $(git status --porcelain | wc -l)"
echo "== commit delta footprint (base..HEAD) =="
git diff --stat "$BASE..$FEAT" -- builds/demo179 2>/dev/null | tail -20
echo "--- name-only demo179 ---"
git diff --name-only "$BASE..$FEAT" 2>/dev/null | head -40
echo "== demo179 hashes =="
sha256sum builds/demo179/index.html builds/demo179/world.js builds/demo179/game3.js builds/demo179/test3.mjs builds/demo179/lite.html builds/demo179/_built_module3.mjs builds/demo179/build3.py builds/demo179/page3.html
echo "expected index: 884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63"
echo "expected world: 64dc3b77581966a822a121c24a0e468ddd464195a482de0330bdb0ac00829f56"
echo "expected game3: 58bdf83c5513e6f3004154a3a0015fbbd1d7569e5a30b642a6c266af185099c5"
echo "expected test3: dabfc0832c645767a0cd0a0ec600f12740844b15711bcc157ba83c8f2dd325"
echo "== NF_SHIP_EE in demo179/index.html =="
echo "NF_SHIP_EE:1792 count in index.html: $(grep -o 'NF_SHIP_EE:1792' builds/demo179/index.html | wc -l)"
echo "all NF_SHIP_EE tokens in index.html:"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo179/index.html | sort | uniq -c || true
echo "total NF_SHIP_EE occurrences in index.html: $(grep -o 'NF_SHIP_EE' builds/demo179/index.html | wc -l)"
