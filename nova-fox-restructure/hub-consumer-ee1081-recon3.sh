#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== FULL game3 delta demo38->demo39 ==="
diff -u builds/demo38/game3.js builds/demo39/game3.js
echo "=== FULL test3 delta ==="
diff -u builds/demo38/test3.mjs builds/demo39/test3.mjs
echo "=== demo40 renderBoard full ==="
sed -n '5336,5400p' builds/demo40/game3.js
echo "=== demo40 page3 board panel ==="
sed -n '750,800p' builds/demo40/page3.html
echo "=== demo40 cdp harness header ==="
sed -n '1,60p' builds/demo40/cdp_test3.mjs
echo "=== demo40 cdp idea section location ==="
grep -n 'idea door:\|idea:' builds/demo40/cdp_test3.mjs | head -30
echo "=== demo39 cdp roadmap section full ==="
diff -u builds/demo38/cdp_test3.mjs builds/demo39/cdp_test3.mjs
echo "=== Item2 G1 markers ==="
echo "--- demo37 commit msg ---"; git log --oneline -1 81a538c
grep -n 'contentBounds\|renderedBounds\|svgBounds\|viewBox' builds/demo38/forms.js builds/demo40/forms.js builds/demo35/forms.js 2>/dev/null | head -30
echo "--- forms.js shas ---"; sha256sum builds/demo35/forms.js builds/demo37/forms.js builds/demo38/forms.js builds/demo39/forms.js builds/demo40/forms.js
echo "--- test names form G1 in demo38 vs demo40 ---"
grep -n 'form:' builds/demo38/test3.mjs | sed -n '1,40p'
echo "==== demo40 form checks ===="
grep -n 'form:' builds/demo40/test3.mjs | sed -n '1,40p'
echo "=== demo40 game3 NF token + EE line ==="
sed -n '20,26p' builds/demo40/game3.js
grep -n 'NF_EE\|EE =' builds/demo40/build3.py | head -20
sed -n '108,125p' builds/demo40/build3.py
echo "=== DONE RECON3 ==="
