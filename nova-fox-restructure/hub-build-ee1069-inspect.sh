#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN=$(git rev-parse origin/exo)"
git status --porcelain | head -20
sha256sum builds/demo38/index.html; stat -c '%s' builds/demo38/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo38/index.html | sort | uniq -c
ls builds/ | tail -20
echo "=== ports in lineage ==="
grep -rho 'NF_PORT[^;]*\|93[0-9][0-9]\|94[0-9][0-9]' builds/demo*/cdp_test3.mjs 2>/dev/null | sort -u | head -60
echo "=== demo38 cdp port lines ==="
grep -n 'PORT\|9335\|936\|937\|938\|939' builds/demo38/cdp_test3.mjs | head -20
echo "=== ideas.js ==="
cat builds/demo38/ideas.js
echo "=== page3 board section ==="
grep -n 'board' builds/demo38/page3.html | head -40
echo "=== game3 renderBoard family ==="
grep -n 'renderBoard\|renderEco\|renderFormPanel\|ideaStateText\|IDEA_STATE_LABELS\|ideaRowEl\|board-note\|board-roadmap' builds/demo38/game3.js | head -60
