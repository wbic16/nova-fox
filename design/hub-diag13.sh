#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo '=== unit failures (pre-build) ==='
node test3.mjs 2>&1 | grep '^FAIL'
echo '=== wp declarations in cdp ==='
grep -n 'const wp' cdp_test3.mjs
echo '=== demo13 section start in merged cdp ==='
grep -n 'ESC MENU\|esc menu\|demo13' cdp_test3.mjs | head -5
sed -n '1420,1465p' cdp_test3.mjs
