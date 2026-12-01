#!/bin/bash
set -u
rm -rf ~/nf-repo/builds/demo173
ls -d ~/nf-repo/builds/demo173 2>/dev/null && echo "STILL_EXISTS" || echo "demo173 removed from nf-repo"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo 2>/dev/null || echo MISSING)"
git ls-remote origin exo
echo "--- status porcelain ---"
git status --porcelain | head -20
echo "status lines: $(git status --porcelain | wc -l)"
echo "tracked changes: $(git status --porcelain | grep -v '^??' | wc -l)"
cd ~/nf-build-ee1761
echo "build worktree HEAD: $(git rev-parse HEAD)"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
git status --porcelain
sha256sum builds/demo173/index.html
git ls-remote origin ee1761-prince-mesa-redesign
