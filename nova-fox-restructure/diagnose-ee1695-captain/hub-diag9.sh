#!/bin/bash
set +e
echo "=== world.js hunk 1 (accel) ==="
diff -u /tmp/w158.js /tmp/w159.js | sed -n '/@@ -536,7/,/@@ -2818/p' | head -40
echo "=== world.js hunk 2 (stride ledger / _monsterMove) ==="
diff -u /tmp/w158.js /tmp/w159.js | sed -n '/@@ -2818,7/,/@@ -4235/p' | head -40
echo "=== monsterAccelFor full (159) ==="
L=$(grep -n "function monsterAccelFor" /tmp/w159.js | head -1 | cut -d: -f1); echo "line $L"
sed -n "$((L-30)),$((L+40))p" /tmp/w159.js
echo "=== DIAG9 DONE ==="
