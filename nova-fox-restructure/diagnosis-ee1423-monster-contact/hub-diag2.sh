#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== waitFor definition ==="
grep -n "function waitFor\|const waitFor\|async function waitFor" builds/demo82/cdp_test3.mjs
sed -n '100,165p' builds/demo82/cdp_test3.mjs
echo "=== monster contact check implementation L940-1010 ==="
sed -n '940,1010p' builds/demo82/cdp_test3.mjs | cat -n | sed 's/^/rel /'
echo "--- absolute lines 950-1000 ---"
awk 'NR>=950 && NR<=1000 {printf "%d: %s\n", NR, $0}' builds/demo82/cdp_test3.mjs
echo "=== #77 console lines 85-135 ==="
sed -n '85,135p' /tmp/e2e77-console.txt
echo "=== #76 console lines 85-135 ==="
sed -n '85,135p' /tmp/nf1419-console.txt
echo "=== #75 console lines 85-135 ==="
sed -n '85,135p' /tmp/e2e75-console.txt
echo "=== diff cdp demo81 vs demo82 stat ==="
diff builds/demo81/cdp_test3.mjs builds/demo82/cdp_test3.mjs | head -60
echo "DIAG2_DONE"
