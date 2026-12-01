#!/bin/bash
set -u
G=~/nf-repo/builds/demo73/game3.js
echo "=== sfx contactNoise def bb9ee49 ==="
sed -n '450,510p' $G
echo "=== hit path bb9ee49 around 5399 ==="
sed -n '5360,5420p' $G
echo "=== key() and waitFor() helpers in harness 54 ==="
grep -n "async function key\|function key\|async function waitFor\|const sleep\|function sleep" /tmp/nf-e2e-54/harness.mjs | head
sed -n '1,120p' /tmp/nf-e2e-54/harness.mjs | grep -n -A12 "waitFor\|sleep" | head -60
echo "=== prior e2e work dirs ==="
ls -d /tmp/nf-e2e-* 2>&1
for d in /tmp/nf-e2e-49 /tmp/nf-e2e-50 /tmp/nf-e2e-51 /tmp/nf-e2e-52 /tmp/nf-e2e-53; do echo "--- $d"; grep -E "landed hit|monster contact drops|fight #24" $d/e2e.log 2>&1; done
echo "=== correction code game3 bb9ee49 ==="
grep -n "gravityCorrection\|Correction" ~/nf-repo/builds/demo73/game3.js ~/nf-repo/builds/demo73/world.js | head -30
sed -n '7680,7730p' ~/nf-consumer-ee1352/builds/demo73/game3.js
echo "=== world gravityCorrection def ==="
sed -n '2230,2300p' ~/nf-consumer-ee1352/builds/demo73/world.js
