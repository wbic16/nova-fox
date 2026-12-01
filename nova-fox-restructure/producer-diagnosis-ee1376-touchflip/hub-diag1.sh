#!/bin/bash
set +e
mkdir -p /tmp/nf1376
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | head -5
echo "HEAD=$(git rev-parse HEAD) origin/exo=$(git rev-parse origin/exo)"
echo "=== LOG ebd9b62..b6550d4 ==="
git log --oneline ebd9b62..b6550d4
echo "=== STAT ==="
git diff --stat ebd9b62..b6550d4
echo "=== NAME-STATUS ==="
git diff --name-status ebd9b62..b6550d4
echo "=== FULL DIFF saved ==="
git diff ebd9b62..b6550d4 > /tmp/nf1376/tuning.diff
wc -l /tmp/nf1376/tuning.diff; wc -c /tmp/nf1376/tuning.diff
echo "=== diff per file stat ==="
git diff --numstat ebd9b62..b6550d4
# Tuning commit message
git log -1 --format=full b6550d4
echo "=== worktrees/branches ==="
git worktree list; git branch -a | head -40
ls -d ~/nf-tune2 ~/nf-flicker ~/nf-repo/builds/demo7* 2>&1
echo "=== demo75 in nf-repo ==="
ls builds/demo75/ 2>&1 | head -30
echo "=== demo73 vs demo75 diff -rq (sources only) ==="
diff -rq builds/demo73 builds/demo75 2>&1 | head -60
