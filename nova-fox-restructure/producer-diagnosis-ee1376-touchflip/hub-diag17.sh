#!/bin/bash
set +e
echo "=== flip/ceiling/gravity oks in console60 ==="
grep -E "flip|ceiling|gravity|correction" /tmp/nf1376/console60.txt
echo "=== same in console63 ==="
grep -E "flip|ceiling|gravity|correction" /tmp/nf1376/console63.txt | head -20
echo "=== hash demo73 vs demo75 index/world (nf-repo) ==="
cd ~/nf-repo/builds && sha256sum demo73/index.html demo75/index.html demo73/world.js demo75/world.js demo73/cdp_test3.mjs demo75/cdp_test3.mjs
