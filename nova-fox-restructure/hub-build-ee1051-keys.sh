#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo35 || exit 99
grep -n 'keys.add\|keys.delete\|addEventListener("keydown"\|addEventListener("keyup"' game3.js | head -20
echo "=== game key handler context ==="
grep -n 'const keys' game3.js
sed -n '4840,4930p' game3.js
