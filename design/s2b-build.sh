#!/bin/bash
# s2b-build.sh — rebuild artifacts in the working tree, then unit.
set -u
D=~/nf-env/areas/s2bgate/engine/integration
cd "$D" || exit 1
echo "== assets before =="
ls assets/
python3 build3.py --lite > /tmp/s2b-build.log 2>&1
rc=$?
tail -5 /tmp/s2b-build.log
echo "build rc=$rc"
echo "== assets after =="
ls assets/
echo "== artifact sizes + stamp =="
ls -l index.html lite.html _built_module3.mjs | awk '{print $5, $9}'
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
grep -o 'NF_SHIP_EE:[0-9]*' lite.html | sort | uniq -c
echo "== lite size check (cap 1900000) =="
stat -c '%s %n' lite.html
