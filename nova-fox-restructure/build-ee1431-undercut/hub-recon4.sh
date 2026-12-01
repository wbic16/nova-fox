#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
echo "=== game3 monsterHurt/Morph ==="; sed -n '320,360p' game3.js
echo "=== buildMonsterMesh ==="; sed -n '4533,4660p' game3.js
echo "=== introKindKey ==="; sed -n '4678,4695p' game3.js
echo "=== mesh sync kind lists 7000,7280 ==="; sed -n '7004,7012p' game3.js; sed -n '7278,7286p' game3.js
echo "=== test bracehold full ==="; sed -n '5905,6120p' test3.mjs
