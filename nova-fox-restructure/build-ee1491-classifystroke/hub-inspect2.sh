#!/bin/bash
cd ~/nf-repo/builds/demo94 || exit 1
grep -n "function check\|let pass\|let fail\|^let pass\|pass =\|fail =" test3.mjs | head -20
sed -n '120,200p' test3.mjs
echo "---CDP touch tri---"
sed -n '1630,1665p' cdp_test3.mjs
wc -l game3.js test3.mjs cdp_test3.mjs
ls
