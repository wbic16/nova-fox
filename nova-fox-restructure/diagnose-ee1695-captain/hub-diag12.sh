#!/bin/bash
set +e
W=/tmp/w159.js
echo "=== 3340-3480 (_guardianTick / guardianPhase) ==="
sed -n '3340,3480p' $W
echo "=== DIAG12 DONE ==="
