#!/bin/bash
set +e
echo "=== MERGED hunt block 1585-1690 ==="
sed -n '1585,1690p' /tmp/nf1373/merged/world.js | cat -n
echo "=== FLICKER hunt block 1454,1560 ==="
sed -n '1454,1560p' /tmp/nf1373/flick/world.js | cat -n
