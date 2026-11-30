#!/bin/bash
# s2b-recon.sh — locate console/rift code in the demo49 tree (read-only).
set -u
D=~/nf-env/areas/s2bgate/builds/demo49
cd "$D" || exit 1
echo "== game3.js: console symbols =="
grep -n 'NF_COMMANDS\|nfConsoleRun\|nfLeg\|runall\|rift-straight\|rift-veer\|rift-slope\|gated\|gameToken' game3.js | head -80
echo "== sizes =="
wc -l game3.js test3.mjs cdp_test3.mjs probe-s2.mjs
