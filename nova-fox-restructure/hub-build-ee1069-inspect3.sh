#!/bin/bash
set -eu
cd /home/wbic16/nf-repo/builds/demo38
echo "=== test3 ideas import ==="; sed -n '30,45p' test3.mjs
echo "=== cdp 1960,2140 ==="; sed -n '1960,2140p' cdp_test3.mjs
echo "=== cdp head helpers ==="; sed -n '1,60p' cdp_test3.mjs
echo "=== board toggle exposure ==="; grep -n 'toggleBoard\|NOVA_FOX3\|board:' game3.js | head -30
echo "=== cdp board checks ==="; grep -n 'board' cdp_test3.mjs | head -30
