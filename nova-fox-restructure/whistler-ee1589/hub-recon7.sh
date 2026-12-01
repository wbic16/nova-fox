#!/bin/bash
D=/home/wbic16/nf-repo/builds/demo116
grep -n "const sub\|sub = \|import.*world" $D/game3.js | head -5
grep -n "world.js\|_built_module" $D/build3.py | head -10
sed -n '6077,6145p' $D/test3.mjs
grep -n "THE BRACEHOLD" $D/test3.mjs | head -3
grep -n "gameSrc\|const gameSrc\|worldSrc" $D/test3.mjs | head -5
sed -n '400,410p' $D/test3.mjs
