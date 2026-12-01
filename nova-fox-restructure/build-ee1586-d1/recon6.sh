#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo114 || exit 1
echo "=== page hud ==="
sed -n '660,690p' page3.html
sed -n '805,835p' page3.html
sed -n '295,320p' page3.html
echo "=== test 2020-2050 ==="
sed -n '2020,2055p' test3.mjs
echo "=== test 8990-9020 ==="
sed -n '8990,9020p' test3.mjs
echo "=== test 12030,12110 ==="
sed -n '12030,12110p' test3.mjs
echo "=== test mint floater search ==="
grep -n 'mint.*floater\|floater.*mint\|1237\|tokensMinted' test3.mjs | head
