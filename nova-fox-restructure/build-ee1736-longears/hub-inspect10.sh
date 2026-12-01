#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
grep -n "world\.js" game3.js | head; grep -n "honeybearHumPhrase" game3.js | head -3
sed -n '1,80p' game3.js
echo "=== world honeybear block 4404-4520 ==="; sed -n '4404,4520p' world.js
echo "=== test honeybear tail 6640-6690 ==="; sed -n '6640,6690p' test3.mjs
