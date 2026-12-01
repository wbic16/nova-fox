#!/bin/bash
# s2b-area.sh — create the s2bgate area from origin/exo and show its layout.
set -eu
cd ~/nf-repo
git fetch origin exo
git ls-remote origin exo
~/nf-env/bin/nf-area.sh create s2bgate
echo "== registry tail =="
tail -3 ~/nf-env/registry/ports.tsv
echo "== area layout =="
ls ~/nf-env/areas/s2bgate/
ls ~/nf-env/areas/s2bgate/builds/ | tail -5
echo "== demo49 tree =="
ls ~/nf-env/areas/s2bgate/builds/demo49/
