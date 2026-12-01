#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "--- BASE demo116 test3.mjs last 14 lines (numbered from file end) ---"
git show e80a801fff42f893792ab9974c368d66479e51d4:builds/demo116/test3.mjs | tail -14 | cat -n
echo "--- D1 demo115 test3.mjs: find D1 block start, show its first 6 + last 10 ---"
git show e782c3cdb40d36a93d00a9d170febbbbe21a501e:builds/demo115/test3.mjs > /tmp/d1test.mjs
grep -n "D1 (F-GAME-88" /tmp/d1test.mjs
tail -10 /tmp/d1test.mjs | cat -n
echo "--- XS1 demo117 test3.mjs: find XS1 block start + last 10 ---"
git show d5d22ce2e6e32fe626054283107d2d9cb40f716b:builds/demo117/test3.mjs > /tmp/xs1test.mjs
grep -n "ExoSand XS-1" /tmp/xs1test.mjs | head -3
tail -10 /tmp/xs1test.mjs | cat -n
echo "--- what precedes each new block in its prod file (6 lines before block start) ---"
D1S=$(grep -n "D1 (F-GAME-88" /tmp/d1test.mjs | head -1 | cut -d: -f1); echo "D1 start=$D1S"; sed -n "$((D1S-7)),$((D1S+2))p" /tmp/d1test.mjs | cat -n
XSS=$(grep -n "ExoSand XS-1 (F-GAME-77" /tmp/xs1test.mjs | head -1 | cut -d: -f1); echo "XS1 start=$XSS"; sed -n "$((XSS-7)),$((XSS+2))p" /tmp/xs1test.mjs | cat -n
echo "=== DIAG3 DONE ==="
