#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== files in demo82 ==="
ls builds/demo82
echo "=== grep rift-slope / two gates / steepest rise across demo82 ==="
grep -rn "rift-slope\|two gates\|steepest rise\|ring feetY" builds/demo82 --include="*.js" --include="*.html" --include="*.mjs" | grep -v cdp_test3 | head -60
echo "=== grep in page3.html / game3.js for nfConsole commands ==="
grep -n "rift-\|nfConsole" builds/demo82/*.js builds/demo82/*.html 2>/dev/null | head -80
echo "DIAG4_DONE"
