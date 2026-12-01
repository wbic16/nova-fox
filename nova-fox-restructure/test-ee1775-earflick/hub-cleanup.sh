#!/bin/bash
set -u
rm -rf ~/nf-repo/builds/demo175
ls -d ~/nf-repo/builds/demo175 2>/dev/null && echo "STILL_EXISTS" || echo "demo175 removed from nf-repo"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
git ls-remote origin exo
echo "--- status porcelain ---"
git status --porcelain | head -20
echo "status lines: $(git status --porcelain | wc -l)"
echo "tracked changes: $(git status --porcelain | grep -v '^??' | wc -l)"
cd ~/nf-build-ee1773
echo "build worktree HEAD: $(git rev-parse HEAD)"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "--- build worktree status ---"
git status --porcelain
sha256sum builds/demo175/index.html builds/demo175/lite.html builds/demo175/game3.js builds/demo175/test3.mjs
