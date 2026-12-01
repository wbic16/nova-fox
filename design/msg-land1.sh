#!/bin/bash
set -e
cd ~/nf-env/areas/demo43/engine/integration
rm -f diag-b.mjs diag-flush.mjs diag-net.mjs
cd ~/nf-repo
git fetch origin exo
echo "head before landing:"
git log --oneline -1 origin/exo
mkdir -p builds/demo45
rsync -a --delete ~/nf-env/areas/demo43/engine/integration/ builds/demo45/
git status --porcelain -- builds/demo45 | head -5
git status --porcelain -- builds/demo45 | wc -l
ls builds/demo45/probe-msg.mjs builds/demo45/world.js >/dev/null && echo "tree staged in workdir"
