#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== sample check lines demo42 ==="
grep -n "check(\|ok(\|FAIL" builds/demo42/cdp_test3.mjs | head -n 60
echo "=== function def sample ==="
grep -n "function \|=> *{" builds/demo42/cdp_test3.mjs | head -n 80
echo "=== section markers ==="
grep -n "console.log\|// ---\|// ===" builds/demo42/cdp_test3.mjs | head -n 120
