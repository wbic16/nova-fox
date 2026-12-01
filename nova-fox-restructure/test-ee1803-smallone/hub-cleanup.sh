#!/bin/bash
set -u
rm -rf ~/nf-repo/builds/demo179
ls -d ~/nf-repo/builds/demo179 2>/dev/null && echo "STILL_EXISTS" || echo "demo179 removed from nf-repo"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
git ls-remote origin exo
echo "--- status porcelain ---"
git status --porcelain | head -20
echo "status lines: $(git status --porcelain | wc -l)"
echo "tracked changes: $(git status --porcelain | grep -v '^??' | wc -l)"
cd ~/nf-build-ee1797
echo "build worktree HEAD: $(git rev-parse HEAD)"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "--- build worktree status ---"
git status --porcelain
echo "status lines: $(git status --porcelain | wc -l)"
sha256sum builds/demo179/index.html builds/demo179/lite.html builds/demo179/world.js builds/demo179/game3.js builds/demo179/test3.mjs
git ls-remote origin ee1797-bouncer
