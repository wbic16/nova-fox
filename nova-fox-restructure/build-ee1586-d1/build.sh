#!/bin/bash
set -e
cd /home/wbic16/nf-d1-ee1586/builds/demo115
echo "--- stamp handling in build3.py ---"
grep -n 'NF_SHIP_EE\|SHIP_EE' build3.py | head -n 20
echo "--- stamp in demo115 index before ---"
grep -o 'NF_SHIP_EE:[0-9]*' index.html
python3 /home/wbic16/edit-d1.py
node --check game3.js && echo "game3 syntax OK"
echo "--- diff stat vs demo114 ---"
diff -q /home/wbic16/nf-repo/builds/demo114/page3.html page3.html || true
diff /home/wbic16/nf-repo/builds/demo114/page3.html page3.html || true
diff /home/wbic16/nf-repo/builds/demo114/game3.js game3.js || true
