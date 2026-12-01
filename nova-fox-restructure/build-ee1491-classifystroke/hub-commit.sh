#!/bin/bash
set -eu
cd ~/nf-repo
echo "--- status ---"
git status --porcelain | head -100
echo "--- status count ---"
git status --porcelain | wc -l
echo "--- outside demo95 ---"
git status --porcelain | grep -v "builds/demo95/" || echo "NONE OUTSIDE demo95"
git add builds/demo95
git status --porcelain | grep -v "^A  builds/demo95/" || echo "ALL STAGED ARE demo95 ADDITIONS"
git -c user.name="nova-fox builder" -c user.email="builder@phext.tech" commit -m "demo95: classifyStroke closing-segment seam fix (engine stream) — build, unit 1697/0" > /tmp/demo95-commit.log 2>&1; echo "COMMIT_EXIT=$?"
cat /tmp/demo95-commit.log
git rev-parse HEAD
git push origin exo > /tmp/demo95-push.log 2>&1; echo "PUSH_EXIT=$?"
cat /tmp/demo95-push.log
echo "HEAD=$(git rev-parse HEAD)"
echo "LSREMOTE=$(git ls-remote origin refs/heads/exo | awk '{print $1}')"
echo "DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -20
