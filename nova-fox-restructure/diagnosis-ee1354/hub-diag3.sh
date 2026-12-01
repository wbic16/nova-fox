#!/bin/bash
set -u
T=~/nf-consumer-ee1352/builds/demo73
R=~/nf-consumer-ee1352
echo "=== grep feedback 24 in cdp_test ==="
grep -n "feedback #24\|landed hit\|contact noise\|noises\|monsterHurt\|fight #24" $T/cdp_test3.mjs | head -120
echo "=== grep correction in cdp_test ==="
grep -n "correction" $T/cdp_test3.mjs | head -120
echo "=== grep correction in all demo73 js/mjs (excl built/index) ==="
grep -rn "correction" $T --include="*.js" --include="*.mjs" | grep -v "_built_module\|index.html" | head -200
echo "=== commit 7f7f1ec show stat ==="
git -C $R show --stat 7f7f1ec 2>&1 | head -60
echo "=== commit 7f7f1ec full diff (cdp/test only) ==="
git -C $R show 7f7f1ec 2>&1 | head -600
