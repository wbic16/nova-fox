#!/bin/bash
set +e
G=/tmp/g159.js
echo "=== death + revive (6995-7030) ==="
sed -n '6995,7030p' $G
echo "=== respawnAtArrival (6863-6900) ==="
sed -n '6863,6900p' $G
echo "=== DIAG20 DONE ==="
