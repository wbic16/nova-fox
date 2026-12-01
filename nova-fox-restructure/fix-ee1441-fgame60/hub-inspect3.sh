#!/bin/bash
cd ~/nf-ee1427/builds/demo88 || exit 1
echo "=== test head/check fn ==="
sed -n '1,260p' test3.mjs
echo "=== rift pin section ==="
sed -n '3470,3560p' test3.mjs
echo "=== fingerprint grep ==="
grep -n "fingerprint\|realm.*hash\|generation pin\|hash" test3.mjs | head -n 120
