#!/bin/bash
set +e
D=~/nf-build-ee1690/builds/demo159
echo "=== game3.js 7025-7110 (strike hint sync) ==="
sed -n '7025,7110p' $D/game3.js
echo "=== game3.js 7170-7260 (encounter begin/end) ==="
sed -n '7170,7260p' $D/game3.js
echo "=== grep guardianEncounter ==="
grep -n "guardianEncounter" $D/game3.js
echo "=== DIAG5 DONE ==="
