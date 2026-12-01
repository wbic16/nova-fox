#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== files in demo77 root ==="; ls builds/demo77/ | head -60
echo "=== ECO_RATES / convertTokens / accrue defs across demo77 sources (excluding built/index) ==="
grep -rn -E "CONVERSION_TOKENS_PER_CREDIT|function convertTokens|function accrue|const ECO_RATES" builds/demo77/*.js builds/demo77/*.mjs 2>/dev/null | grep -v _built | head -40
echo "=== diff demo73 vs demo77 game3.js (unified, first 250 lines) ==="
diff -u builds/demo73/game3.js builds/demo77/game3.js | head -250
