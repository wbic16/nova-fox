#!/bin/bash
set +e
cd ~/nf-ship73-stamp || exit 1
SHIP_EE=$(cat /tmp/ship73-ship-ee.txt); echo "SHIP_EE=$SHIP_EE"
echo "HEAD_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before=$(git rev-parse origin/exo)"
if [ "$(git rev-parse origin/exo)" != "bb9ee4902dcff0df5c4adbfb0254201eaca6bf75" ]; then echo "STOP_EXO_MOVED"; exit 3; fi
git add builds/demo73 2>&1
echo "staged_count=$(git diff --cached --name-only | wc -l)"
git diff --cached --stat | tail -5
git commit -m "demo73: stamp NF_SHIP_EE:$SHIP_EE" 2>&1 | tail -3
echo "stamp_commit=$(git rev-parse HEAD)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "ls_remote:"; git ls-remote origin exo
git log --format='%H %s' -3 HEAD
echo "=== DONE STAMPCOMMIT SHIP73 ==="
