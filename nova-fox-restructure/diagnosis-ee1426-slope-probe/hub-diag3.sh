#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== cdp L1760-1870 (console section intro, conRun def search) ==="
grep -n "conRun\|function con\|rift-slope\|riftSlope" builds/demo82/cdp_test3.mjs | head -40
awk 'NR>=1760 && NR<=1870 {printf "%d: %s\n", NR, $0}' builds/demo82/cdp_test3.mjs
echo "=== cdp L1900-2070 ==="
awk 'NR>=1900 && NR<=2070 {printf "%d: %s\n", NR, $0}' builds/demo82/cdp_test3.mjs
echo "DIAG3_DONE"
