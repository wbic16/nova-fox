#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== cdp diff demo81 vs demo82: hunks + does it touch slope region? ==="
diff builds/demo81/cdp_test3.mjs builds/demo82/cdp_test3.mjs | head -80
echo "--- diff line count ---"
diff builds/demo81/cdp_test3.mjs builds/demo82/cdp_test3.mjs | wc -l
grep -n "slope" <(diff builds/demo81/cdp_test3.mjs builds/demo82/cdp_test3.mjs) || echo "no slope lines in cdp diff"
echo "=== RIFT_RANGE ==="
grep -n "RIFT_RANGE =" builds/demo82/game3.js | head -3
echo "=== beginTransit def head ==="
grep -n "function beginTransit" builds/demo82/game3.js
awk 'NR>=7090 && NR<=7140 {printf "%d: %s\n", NR, $0}' builds/demo82/game3.js | head -60
echo "=== #78 console: any in-page probe lines leaked? ==="
grep -n "two gates\|no crossing in\|rift folded\|went down mid-probe\|PASS  crossed" /tmp/e2e78-console.txt | head -20
echo "=== #75/#76/#77 consoles: same grep ==="
for f in /tmp/e2e75-console.txt /tmp/nf1419-console.txt /tmp/e2e77-console.txt; do echo "--- $f"; grep -n "two gates\|no crossing in" "$f" | head -5; done
echo "DIAG8_DONE"
