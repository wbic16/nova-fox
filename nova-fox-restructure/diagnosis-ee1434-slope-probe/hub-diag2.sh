#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== DIAG2 DELTA demo82 vs demo85 ==="
for f in world.js game3.js cdp_test3.mjs test3.mjs; do echo "--- diffstat $f ---"; diff builds/demo82/$f builds/demo85/$f | grep -c '^[<>]'; done
echo "=== FULL DIFF world.js demo82->demo85 ==="
diff -u builds/demo82/world.js builds/demo85/world.js
echo "=== FULL DIFF game3.js demo82->demo85 ==="
diff -u builds/demo82/game3.js builds/demo85/game3.js
echo "=== DIFF cdp_test3.mjs demo82->demo85 (harness) ==="
diff -u builds/demo82/cdp_test3.mjs builds/demo85/cdp_test3.mjs; echo "cdp_diff_exit=$?"
echo "DIAG2_DONE"
