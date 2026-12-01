#!/bin/bash
cd ~/nf-repo/builds/demo116 || exit 1
echo "=== game3 world import ==="; grep -n "from \"./world.js\"\|from './world.js'" game3.js; sed -n '1,120p' game3.js | grep -n "import" 
awk '/import \{/{f=1} f{print NR": "$0} /from "\.\/world\.js"/{exit}' game3.js | head -n 60
echo "=== test sub construction ==="; grep -n "new Subspace\|Subspace(" test3.mjs | head
grep -n "sandMeltCueAllowed\|SAND_MELT" test3.mjs | head
echo "=== test tail ==="; tail -n 80 test3.mjs
echo "=== test count mechanism ==="; grep -n "let pass\|let fail\|function check\|function ok\|passed\|FAILED" test3.mjs | head -n 30
echo "=== chunkKey ==="; grep -n "function chunkKey" -A 3 game3.js
echo "=== FACES def ==="; sed -n '4555,4570p' game3.js
