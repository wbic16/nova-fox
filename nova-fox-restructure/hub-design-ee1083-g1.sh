#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "=== HEAD (no fetch - read-only local state) ==="; echo "HEAD=$(git rev-parse HEAD)"; echo "origin/exo=$(git rev-parse origin/exo)"
git log --oneline -3
echo "=== STATUS demo41 demo39 demo37 ==="; git status --porcelain -- builds/demo41 builds/demo39 builds/demo37; echo "(end)"
echo "=== FORMS.JS HASHES ==="
for d in demo35 demo37 demo38 demo39 demo40 demo41; do if [ -f builds/$d/forms.js ]; then sha256sum builds/$d/forms.js; wc -c builds/$d/forms.js; fi; done
echo "=== DIFFSTAT forms.js demo41 vs demo39 ==="; diff builds/demo41/forms.js builds/demo39/forms.js | head -n 200; echo "diff_lines_41_vs_39=$(diff builds/demo41/forms.js builds/demo39/forms.js | wc -l)"
echo "=== DIFFSTAT forms.js demo41 vs demo37 ==="; echo "diff_lines_41_vs_37=$(diff builds/demo41/forms.js builds/demo37/forms.js | wc -l)"
echo "=== G1 SYMBOLS ==="
for d in demo37 demo39 demo41; do echo "--- $d ---"; grep -n 'svgContentBounds\|svgNaturalSize\|contentBounds' builds/$d/forms.js | head -40; done
echo "=== FORMS EXPORTS ==="
for d in demo39 demo41; do echo "--- $d ---"; grep -n 'export' builds/$d/forms.js | head -20; done
echo "=== UNIT G1 CHECKS ==="
for d in demo37 demo39 demo40 demo41; do echo "--- $d test3.mjs ---"; grep -n 'G1' builds/$d/test3.mjs | head -20; echo "form_check_count_$d=$(grep -c \"'form:\" builds/$d/test3.mjs)"; grep -c 'form:' builds/$d/test3.mjs; done
echo "=== UNIT DIFF demo41 vs demo39 test3.mjs (forms section) ==="; diff builds/demo41/test3.mjs builds/demo39/test3.mjs | head -n 250
echo "=== CDP FIXTURE PREMISE ==="
for d in demo37 demo39 demo40 demo41; do echo "--- $d cdp_test3.mjs unfit/spill ---"; grep -n 'unfit\|spill\|too big\|does not fit\|fit.*form\|form.*fit' builds/$d/cdp_test3.mjs | head -40; done
echo "=== CDP DIFF demo41 vs demo39 size ==="; echo "diff_lines_cdp_41_vs_39=$(diff builds/demo41/cdp_test3.mjs builds/demo39/cdp_test3.mjs | wc -l)"; diff builds/demo41/cdp_test3.mjs builds/demo39/cdp_test3.mjs | head -n 200
echo "=== DEMO41 INVARIANTS ==="; sha256sum builds/demo41/index.html builds/demo41/forms.js builds/demo41/test3.mjs builds/demo41/cdp_test3.mjs; stat -c '%s %n' builds/demo41/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo41/index.html | sort | uniq -c; grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo41/game3.js | head -10
echo "=== DEMO39 EE1059/1060/1062 G1 CONTEXT IN FORMS ==="; grep -n '65,536\|65536\|1.5' builds/demo39/forms.js builds/demo41/forms.js | head -20
echo "=== DONE ==="
