#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== Captain delta stat (7a64ec3..dfe186c, source files only) ==="
git diff --stat 7a64ec35f50cedcd3a82d8d19df133babc748cfa dfe186cfac623f44902264534f8c03307f46b0a7 -- builds/demo159/world.js builds/demo159/game3.js builds/demo159/test3.mjs 2>&1 | tail -5
echo "=== world.js diff hunks (headers only) ==="
git diff 7a64ec35f50cedcd3a82d8d19df133babc748cfa dfe186cfac623f44902264534f8c03307f46b0a7 -- builds/demo159/world.js | grep -n "^@@" 
echo "=== game3.js diff hunks (headers only) ==="
git diff 7a64ec35f50cedcd3a82d8d19df133babc748cfa dfe186cfac623f44902264534f8c03307f46b0a7 -- builds/demo159/game3.js | grep -n "^@@"
echo "=== DIAG7 DONE ==="
