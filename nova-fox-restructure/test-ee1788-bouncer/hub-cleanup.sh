#!/bin/bash
set -u
rm -rf ~/nf-repo/builds/demo177
ls -d ~/nf-repo/builds/demo177 2>/dev/null && echo "STILL_EXISTS" || echo "demo177 removed from nf-repo"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
git ls-remote origin exo
echo "--- status porcelain ---"
git status --porcelain | head -20
echo "status lines: $(git status --porcelain | wc -l)"
echo "tracked changes: $(git status --porcelain | grep -v '^??' | wc -l)"
cd ~/nf-build-ee1783
echo "build worktree HEAD: $(git rev-parse HEAD)"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "--- build worktree status ---"
git status --porcelain
echo "status lines: $(git status --porcelain | wc -l)"
sha256sum builds/demo177/index.html builds/demo177/lite.html builds/demo177/world.js builds/demo177/game3.js builds/demo177/test3.mjs
git ls-remote origin ee1783-bouncer
