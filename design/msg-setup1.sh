#!/bin/bash
set -e
bash ~/nf-env/bin/nf-area.sh create demo43 2>&1 | tail -3
cd ~/nf-env/areas/demo43
git -C ~/nf-repo rev-parse origin/exo
cp -a builds/demo42 builds/demo43
ls builds/demo43 | head -5
echo "== unit baseline =="
bash ~/nf-env/bin/nf-unit.sh demo43 builds/demo43 2>&1 | tail -5
