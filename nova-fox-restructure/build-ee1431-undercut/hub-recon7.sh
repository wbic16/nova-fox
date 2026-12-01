#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
sed -n '4108,4130p' test3.mjs
echo ===
sed -n '5636,5660p' test3.mjs
echo "=== end of bracehold section / file structure after ==="
awk 'NR>=6120 && NR<=6160' test3.mjs
grep -n "passed\|failed" test3.mjs | tail -5
