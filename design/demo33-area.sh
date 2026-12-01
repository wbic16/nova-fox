#!/bin/bash
set -e
cd ~/nf-repo && git fetch origin exo 2>&1 | tail -2
git rev-parse origin/exo
~/nf-env/bin/nf-area.sh create demo33
ls ~/nf-env/areas/demo33/builds/ | tail -5
ls ~/nf-env/areas/demo33/engine/integration/ | head -20
