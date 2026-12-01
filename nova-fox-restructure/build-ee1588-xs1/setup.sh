#!/bin/bash
set -e
cd ~/nf-repo
git fetch origin exo
git worktree add -b ee1588-exosand-xs1 ~/nf-xs1-ee1588 e80a801fff42f893792ab9974c368d66479e51d4
cp -a ~/nf-repo/builds/demo116 ~/nf-xs1-ee1588/builds/demo117
cd ~/nf-xs1-ee1588
git status --porcelain | head
ls builds/demo117/test3.mjs builds/demo117/world.js builds/demo117/game3.js
echo "=== BASELINE UNIT ==="
cd builds/demo117
node test3.mjs > /tmp/xs1-baseline.txt 2>&1; echo "baseline_exit=$?"
tail -3 /tmp/xs1-baseline.txt
