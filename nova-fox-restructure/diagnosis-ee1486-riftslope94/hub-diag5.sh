#!/bin/bash
set +e
cd ~/nf-repo || exit 1
D=builds/demo94
echo "=== nfLegSlope full ==="
N=$(grep -n "async function nfLegSlope" $D/game3.js | cut -d: -f1); echo "line=$N"; sed -n "${N},$((N+45))p" $D/game3.js
echo "=== hp<=0 death context 5850-5880 ==="
sed -n '5850,5880p' $D/game3.js
echo "=== normalized console diff 93 vs 94 (timestamps stripped) ==="
sed -E 's/^\[[^]]+\] //' /tmp/diag1486-93.txt > /tmp/n93.txt
sed -E 's/^\[[^]]+\] //' /tmp/diag1486-94.txt > /tmp/n94.txt
diff /tmp/n93.txt /tmp/n94.txt
echo "=== normalized diff 92 vs 93 ==="
sed -E 's/^\[[^]]+\] //' /tmp/diag1486-92.txt > /tmp/n92.txt
diff /tmp/n92.txt /tmp/n93.txt | head -60
echo "=== END ==="
