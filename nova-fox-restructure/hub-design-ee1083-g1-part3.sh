#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== CDP UNFIT FIXTURE demo41 lines 1230-1280 ==="; sed -n '1230,1280p' builds/demo41/cdp_test3.mjs
echo "=== CDP UNFIT FIXTURE demo39 lines 1515,1570 ==="; sed -n '1515,1570p' builds/demo39/cdp_test3.mjs
echo "=== CDP UNFIT FIXTURE demo37 lines 1515,1570 ==="; sed -n '1515,1570p' builds/demo37/cdp_test3.mjs
echo "=== FORMS CALLER demo39 lines 645,680 ==="; sed -n '645,680p' builds/demo39/forms.js
echo "=== FORMS CALLER demo41 lines 445,480 ==="; sed -n '445,480p' builds/demo41/forms.js
echo "=== UNIT G1 FULL demo39 lines 1330,1375 ==="; sed -n '1330,1375p' builds/demo39/test3.mjs
echo "=== UNIT SVG FIXTURE demo41 lines 1445,1500 ==="; sed -n '1445,1500p' builds/demo41/test3.mjs
echo "=== DONE PART3 ==="
