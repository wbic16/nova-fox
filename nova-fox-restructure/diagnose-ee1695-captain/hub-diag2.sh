#!/bin/bash
set +e
D=~/nf-build-ee1690/builds/demo159
echo "=== waitFor definition in cdp_test3.mjs ==="
grep -n "waitFor" $D/cdp_test3.mjs | head -8
sed -n '1,120p' $D/cdp_test3.mjs | grep -n -A 20 "function waitFor\|const waitFor\|waitFor ="
echo "=== strike-hint test block (1080-1180) ==="
sed -n '1080,1180p' $D/cdp_test3.mjs
echo "=== DIAG2 DONE ==="
