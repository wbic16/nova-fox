#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== cdp_test3 ladder/economy line numbers demo77 ==="
grep -n -E "ladder|ten conversions|buying the pip|Beat 2 rung|function check|const check|check =" builds/demo77/cdp_test3.mjs | head -60
echo "=== check helper definition ==="
grep -n -E "passed|failed|results" builds/demo77/cdp_test3.mjs | head -30
