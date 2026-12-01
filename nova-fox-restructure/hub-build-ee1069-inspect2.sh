#!/bin/bash
set -eu
cd /home/wbic16/nf-repo/builds/demo38
echo "=== page3 590-630 ==="; sed -n '590,630p' page3.html
echo "=== game3 3600,3650 ==="; sed -n '3600,3650p' game3.js
echo "=== game3 3830,3960 ==="; sed -n '3830,3960p' game3.js
echo "=== build3.py ==="; cat build3.py
echo "=== test3 imports + idea checks ==="; grep -n 'ideas\|parseIdeas\|from ' test3.mjs | head -40
echo "=== test3 tail ==="; tail -30 test3.mjs
echo "=== cdp idea section markers ==="; grep -n 'idea door:\|ideaCoord\|9353\|NF_CHROME\|NF_URL\|const URL\|file:' cdp_test3.mjs | head -40
echo "=== realmrow css ==="; grep -n 'realmrow\|realmname2\|realmstatus' page3.html game3.js | head -20
