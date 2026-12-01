#!/bin/bash
set +e
cd ~/nf-repo/builds/demo100 || exit 1
echo "=== FAILING CHECK ANATOMY cdp_test3.mjs ==="
grep -n "beyond subspace range" cdp_test3.mjs
grep -n "fox vision" cdp_test3.mjs
ln=$(grep -n "beyond subspace range" cdp_test3.mjs | head -1 | cut -d: -f1); echo "fail_line=$ln"; sed -n "$((ln-120)),$((ln+60))p" cdp_test3.mjs | cat -n
echo "=== check() definition ==="
sed -n '1,80p' cdp_test3.mjs
echo "=== sleep/waitFor helpers ==="
grep -n "function sleep\|const sleep\|waitFor\|function key" cdp_test3.mjs | head -40
echo "=== DONE ==="
