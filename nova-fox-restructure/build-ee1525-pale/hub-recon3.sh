#!/bin/bash
set +e
cd ~/nf-repo/builds/demo98 || exit 9
echo "=== BLOOM SECTION ==="
sed -n '7264,7490p' test3.mjs
echo "=== REACH TAIL ==="
sed -n '7690,7730p' test3.mjs
echo "=== END OF FILE ==="
tail -n 30 test3.mjs
wc -l test3.mjs
