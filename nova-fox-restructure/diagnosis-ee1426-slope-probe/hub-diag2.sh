#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== grep slope in demo82 cdp_test3.mjs ==="
grep -n "slope probe\|slope\|carve\|standable" builds/demo82/cdp_test3.mjs | head -120
echo "=== grep console: prefix mechanism ==="
grep -n "console:" builds/demo82/cdp_test3.mjs | head -120
grep -n "consoleErrors\|console.*error\|pageError\|checkConsole\|consoleChecks" builds/demo82/cdp_test3.mjs | head -120
echo "DIAG2_DONE"
