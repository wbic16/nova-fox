#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "--- builds in nf-repo ---"; ls builds/ | tail -20
echo "--- flicker delta vs merge-base ---"
MB=$(git merge-base exo flicker-build); echo "merge_base=$MB"
git diff --stat $MB flicker-build | tail -20
echo "flicker touches cdp_test3?"; git diff --name-only $MB flicker-build | grep -i cdp || echo "NO cdp file in flicker delta"
echo "--- demo73 harness hash ---"; sha256sum builds/demo73/cdp_test3.mjs
echo "--- flicker tree harness hash ---"; sha256sum ~/nf-flicker/builds/demo74/cdp_test3.mjs 2>/dev/null || ls ~/nf-flicker/builds/
echo "--- create worktree ---"
if [ -d ~/nf-harnessfix ]; then echo "nf-harnessfix EXISTS"; cd ~/nf-harnessfix && git rev-parse HEAD && git branch --show-current; else
git worktree add -b harness-touchfix-ee1379 ~/nf-harnessfix b6550d4b5654bd8238f2515023a47e3f33a00c7d 2>&1 | tail -3
fi
cd ~/nf-harnessfix && echo "WT_HEAD=$(git rev-parse HEAD)" && echo "WT_BRANCH=$(git branch --show-current)" && git status --porcelain | head
