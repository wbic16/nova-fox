#!/bin/bash
set +e
echo "=== DIAG EE1445-3 CROSSHOME + SECTIONS CODE ==="
cd ~/nf-repo || exit 1
echo "--- crossHomeToNova source demo88 ---"
grep -n "crossHomeToNova\|crossHomeSnap" builds/demo88/cdp_test3.mjs | head -60
sed -n '150,240p' builds/demo88/cdp_test3.mjs
echo "--- fox vision section location ---"
grep -n "fox vision\|deep room is the Hall\|crossHomeToNova" builds/demo88/cdp_test3.mjs | head -80
echo "--- console section: veer/straight/slope normalization ---"
grep -n "veer probe\|straight probe\|slope probe\|conRun" builds/demo88/cdp_test3.mjs | head -80
echo "--- sed veer..slope 1850,2060 ---"
sed -n '1850,2060p' builds/demo88/cdp_test3.mjs
echo "DIAG3_DONE"
