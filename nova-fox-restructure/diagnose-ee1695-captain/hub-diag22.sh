#!/bin/bash
set +e
G=/tmp/g159.js
echo "=== checkMonsterContact callers ==="
grep -n "checkMonsterContact()" $G
echo "=== sub.tick call context (13430-13480) ==="
sed -n '13430,13480p' $G
echo "=== DIAG22 DONE ==="
