#!/bin/bash
set +e
cd ~/nf-ship73-stamp || exit 1
echo "HEAD=$(git rev-parse HEAD)"
echo "status:"; git status --porcelain | head -20
cd builds/demo73 || exit 1
echo "index_size=$(stat -c %s index.html)"
sha256sum index.html
echo "NF tokens:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
grep -o 'NF_SHIP_EE:[0-9]*' lite.html | sort | uniq -c
echo "title:"; grep -o '<title>[^<]*</title>' index.html | head -3
echo "=== music manifest ==="
cat assets/*/music/manifest.json 2>/dev/null | head -c 4000; echo
ls assets/*/music/ 2>/dev/null | head -40
cat assets/*/manifest.json 2>/dev/null | head -c 3000; echo
echo "=== grep musicState in game3 ==="
grep -n "musicState\|trackId\|REALM.*track\|music.*realm\|stem" game3.js | head -120
echo "=== NOVA_FOX3 hooks ==="
grep -n "NOVA_FOX3" game3.js | head -80
