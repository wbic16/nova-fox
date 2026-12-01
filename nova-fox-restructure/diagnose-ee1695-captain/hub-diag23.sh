#!/bin/bash
set +e
G=/tmp/g159.js
echo "=== frame loop around checkMonsterContact call (13270-13330) ==="
sed -n '13270,13330p' $G
echo "=== introUntil assignments ==="
grep -n "introUntil" $G | head -20
echo "=== DIAG23 DONE ==="
