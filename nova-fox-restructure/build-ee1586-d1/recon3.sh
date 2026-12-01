#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo114 || exit 1
echo "=== totalScore def ==="
grep -rn 'totalScore\|function.*[Ss]core\|inscribe' *.js *.mjs 2>/dev/null | grep -v _built | head -n 300
echo "=== coinFloater def ==="
grep -n 'coinFloater' game3.js world.js economy.js *.js | head -n 100
