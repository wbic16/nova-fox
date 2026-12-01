#!/bin/bash
# s2b-recon2.sh — who calls the legs; S-2 pins; harness console section.
set -u
D=~/nf-env/areas/s2bgate/builds/demo49
cd "$D" || exit 1
echo "== leg/console callers across tree =="
grep -n 'nfLegStraight\|nfLegVeer\|nfLegSlope\|nfRunAll\|nfConsoleRun\|runall\|rift-straight\|rift-veer\|rift-slope' cdp_test3.mjs probe-s2.mjs test3.mjs lite_e2e.mjs menu_e2e.mjs 2>/dev/null | head -60
echo "== S-2 pins in test3.mjs =="
grep -n 'gated\|REFUSED\|console' test3.mjs | head -40
echo "== window test hook in game3.js =="
sed -n '8975,8990p' game3.js
