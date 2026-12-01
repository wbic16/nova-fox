#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== UNIT G1 CHECKS ==="
for d in demo37 demo39 demo40 demo41; do echo "--- $d test3.mjs ---"; grep -n 'G1' builds/$d/test3.mjs | head -20; echo "form_check_count_$d:"; grep -c "form:" builds/$d/test3.mjs; done
echo "=== UNIT DIFF demo41 vs demo39 test3.mjs (forms section) ==="; diff builds/demo41/test3.mjs builds/demo39/test3.mjs | head -n 250; echo "diff_lines_test3_41_vs_39=$(diff builds/demo41/test3.mjs builds/demo39/test3.mjs | wc -l)"
echo "=== CDP FIXTURE PREMISE ==="
for d in demo37 demo39 demo40 demo41; do echo "--- $d cdp_test3.mjs unfit/spill ---"; grep -n 'unfit\|spill\|too big\|does not fit\|fit' builds/$d/cdp_test3.mjs | head -60; done
echo "=== CDP DIFF demo41 vs demo39 size ==="; echo "diff_lines_cdp_41_vs_39=$(diff builds/demo41/cdp_test3.mjs builds/demo39/cdp_test3.mjs | wc -l)"; diff builds/demo41/cdp_test3.mjs builds/demo39/cdp_test3.mjs | head -n 300
echo "=== DEMO41 INVARIANTS ==="; sha256sum builds/demo41/index.html builds/demo41/forms.js builds/demo41/test3.mjs builds/demo41/cdp_test3.mjs; stat -c '%s %n' builds/demo41/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo41/index.html | sort | uniq -c; grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo41/game3.js | head -10
echo "=== DEMO39 EE1059/1060/1062 G1 CONTEXT IN FORMS ==="; grep -n '65536\|1.5' builds/demo39/forms.js builds/demo41/forms.js | head -20
echo "=== DONE PART2 ==="
