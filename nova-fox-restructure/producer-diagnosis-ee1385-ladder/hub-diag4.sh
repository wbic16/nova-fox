#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== check() lines 25-45 demo77 ==="
sed -n '25,45p' builds/demo77/cdp_test3.mjs | cat -n
echo "=== economy+ladder section lines 1150,1230 demo77 ==="
sed -n '1150,1230p' builds/demo77/cdp_test3.mjs
echo "=== section headers order (grep comments / await sections) ==="
grep -n -E "^  // [A-Z]|^  // THE|^  // [a-z]+:" builds/demo77/cdp_test3.mjs | head -80
