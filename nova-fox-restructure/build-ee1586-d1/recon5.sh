#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo114 || exit 1
echo "=== syncHud callers ==="
grep -n 'syncHud' game3.js test3.mjs
echo "=== test coinFloater/scoreline/opt ==="
grep -n 'coinFloater\|scoreline\|questline\|extras\|\.opt\|coinfloat' test3.mjs | head -n 120
echo "=== page3 coinfloat css/html ==="
grep -n 'coinfloat' page3.html game3.js | head -n 60
echo "=== test harness head ==="
sed -n '1,120p' test3.mjs
