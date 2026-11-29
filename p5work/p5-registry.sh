#!/bin/bash
set -eu
cd ~/nf-repo
git fetch origin exo -q
HEAD=$(git rev-parse HEAD); ORIGIN=$(git rev-parse origin/exo)
echo "HEAD=$HEAD ORIGIN=$ORIGIN"
[ "$HEAD" = "$ORIGIN" ] || { echo "ABORT: local HEAD != origin/exo"; exit 3; }
if [ -n "$(git status --porcelain -- docs/SCROLL-REGISTRY.md)" ]; then echo "ABORT: registry file dirty"; exit 4; fi
python3 /home/wbic16/p5-registry.py
git commit -m "scroll registry: allocate 1.1.1/1.1.10/1.1.1 to realmgen (P-5, EE 1087 batch) — lands immediately before the first writer's tree commit, per the allocation rule" -- docs/SCROLL-REGISTRY.md
git fetch origin exo -q
git push origin exo
git ls-remote origin exo
