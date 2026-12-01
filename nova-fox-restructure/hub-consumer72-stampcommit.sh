#!/bin/bash
set +e
cd ~/nf-gfix || exit 1
SHIP_EE=$(cat /tmp/consumer72-ship-ee.txt)
echo "SHIP_EE=$SHIP_EE HEAD_before=$(git rev-parse HEAD)"
git add builds/demo72 2>&1
git status --porcelain | head -20
git commit -m "demo72: stamp NF_SHIP_EE:$SHIP_EE" 2>&1 | tail -3
echo "stamp_commit=$(git rev-parse HEAD)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
git ls-remote origin exo
git log --format='%H %s' -5 HEAD
echo "=== DONE STAMPCOMMIT ==="
