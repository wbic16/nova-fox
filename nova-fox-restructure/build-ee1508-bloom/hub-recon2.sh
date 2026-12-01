#!/bin/bash
set +e
cd ~/nf-repo/builds/demo96 || exit 9
echo "===HUNT 1735,2000==="
sed -n '1735,2000p' world.js
echo "===GAME3 hurt 320,375==="
sed -n '320,375p' game3.js
echo "===GAME3 eyes/mesh 4640,4830==="
sed -n '4640,4830p' game3.js
echo "===WITHE TEST END 7036,7270==="
sed -n '7036,7270p' test3.mjs
