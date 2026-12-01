#!/bin/bash
set -u
rm -rf ~/nf-repo/builds/demo157
ls -d ~/nf-repo/builds/demo157 2>/dev/null && echo "STILL_EXISTS" || echo "demo157 removed from nf-repo"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- status porcelain ---"
git status --porcelain | head -20
echo "status lines: $(git status --porcelain | wc -l)"
cd ~/nf-build-ee1679
echo "build worktree HEAD: $(git rev-parse HEAD)"
git status --porcelain
sha256sum builds/demo157/index.html ~/nf-variants/manifest.json ~/nf-variants/fragments.json
