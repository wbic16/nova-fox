#!/bin/bash
# s2b-delta.sh — enumerate my full delta: area engine/integration
# (seeded as an exact copy of builds/demo49, then edited + built)
# vs the area's untouched builds/demo49.
set -u
A=~/nf-env/areas/s2bgate
diff -rq "$A/builds/demo49" "$A/engine/integration" || true
echo "== EE now =="
python3 -c "import time; print(int((time.time()-1795327200)//420)+1)"
echo "== exo head now =="
cd ~/nf-repo && git fetch origin exo 2>/dev/null; git ls-remote origin exo
git ls-tree --name-only origin/exo builds/ | grep -o 'demo[0-9]*' | sort -t o -k2 -n | tail -3
