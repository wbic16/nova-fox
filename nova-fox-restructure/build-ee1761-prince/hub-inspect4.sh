#!/bin/bash
cd ~/nf-build-ee1761/builds/demo173 || exit 9
sed -n '6170,6560p' game3.js
echo "===SUN/SHADOW==="
grep -n 'sun\|shadow\|DirectionalLight' game3.js | head -60
echo "===REALMS world==="
grep -n 'logos\|cold\|REALM' world.js | grep -i 'realm.*=\|id:' | head -40
grep -n 'export const REALMS\|function realmById' world.js
sed -n "$(grep -n 'export const REALMS' world.js | cut -d: -f1),+40p" world.js
