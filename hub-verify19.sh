#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo19 || exit 1
echo '=== scheme.js ==='
cat scheme.js
echo '=== nf.scheme occurrences in demo19 sources ==='
grep -n 'nf.scheme' game3.js page3.html scheme.js test3.mjs cdp_scheme_test.mjs 2>/dev/null | head -20
echo '=== title toggle ==='
grep -n -i 'Controls:' page3.html game3.js | head -8
echo '=== N-03 variant follows scheme? ==='
grep -n 'scheme' game3.js | head -25
echo '=== demo19 unit (hub, expect 229/229 per audit) ==='
node test3.mjs 2>&1 | tail -2
