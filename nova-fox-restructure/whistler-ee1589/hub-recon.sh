#!/bin/bash
set -e
cd /home/wbic16/nf-repo
git fetch origin exo 2>&1 | tail -2
echo "HEAD $(git rev-parse HEAD) ORIGIN $(git rev-parse origin/exo)"
git status --porcelain | head -5; echo "dirty-count $(git status --porcelain | wc -l)"
# next free tree: scan all worktrees' builds
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do ls "$wt/builds" 2>/dev/null; done | sort -u | grep -E '^demo1(1[0-9]|2[0-9])$' | sort
echo "--- worktrees with demo117:"
grep -rl demo117 --include=index.html builds 2>/dev/null | head -3 || true
ls -d /home/wbic16/nf-*/builds/demo117 2>/dev/null || echo "demo117 FREE everywhere"
ls -d /home/wbic16/nf-*/builds/demo115 /home/wbic16/nf-*/builds/demo113 2>/dev/null || true
D=builds/demo116
ls $D
echo "--- flicker in world.js"
grep -n "flicker" $D/world.js | head -60
echo "--- flicker in game3.js"
grep -n "flicker" $D/game3.js | head -80
echo "--- flicker in test3.mjs"
grep -n "flicker" $D/test3.mjs | head -60
