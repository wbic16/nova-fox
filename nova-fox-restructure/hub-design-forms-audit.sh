#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "HEAD=$(git rev-parse HEAD)"
cd builds/demo36 || exit 99
echo "=== files ==="
ls -l forms.js game3.js page3.html test3.mjs cdp_test3.mjs index.html 2>&1
sha256sum index.html forms.js
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "=== forms.js full ==="
cat forms.js
echo "=== game3 form refs (grep -n, head 120) ==="
grep -n -i 'form' game3.js | head -120
echo "=== page3 form refs ==="
grep -n -i 'form' page3.html | head -60
echo "=== test3 form checks ==="
grep -n -i 'form' test3.mjs | head -80
echo "=== cdp form checks ==="
grep -n -i 'form' cdp_test3.mjs | head -40
echo "=== svg refs in forms/game ==="
grep -n -i 'svg' forms.js game3.js page3.html | head -60
echo "=== cap/box constants ==="
grep -n -i '4096\|4 \* 1024\|MAX\|cap\|bound\|box\|KB' forms.js | head -60
