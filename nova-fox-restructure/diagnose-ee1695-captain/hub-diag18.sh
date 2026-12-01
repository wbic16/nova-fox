#!/bin/bash
set +e
echo "=== world.js imports ==="
grep -n "^import\|^export class Subspace\|guardianCell" /tmp/w159.js | head -15
echo "=== test3.mjs import block ==="
sed -n '1,60p' ~/nf-build-ee1690/builds/demo159/test3.mjs | grep -n "import\|from" | head -20
echo "=== cellOfBlock ==="
grep -n "function cellOfBlock\|cellOfBlock =" /tmp/w159.js | head -3
echo "=== node version ==="
node --version
echo "=== DIAG18 DONE ==="
