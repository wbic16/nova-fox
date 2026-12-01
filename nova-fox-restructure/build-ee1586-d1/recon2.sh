#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo114 || exit 1
ls
echo "=== page3 opt/scoreline/questline ==="
grep -n 'scoreline\|questline\|class="opt\|\.opt' page3.html | head -n 120
echo "=== game3 score ==="
grep -n 'score' game3.js | head -n 200
echo "=== floater ==="
grep -n 'floater\|in your pack\|material' game3.js | head -n 200
