#!/bin/bash
which google-chrome chromium chromium-browser chrome node python3 2>/dev/null
ls /usr/bin | grep -i -E "chrom|firefox" | head
grep -n "WebSocket\|CDP\|9222\|chrome" ~/nf-ee1522/builds/demo101/cdp_test3.mjs | head -15
sed -n '13130,13150p' ~/nf-ee1522/builds/demo101/game3.js
grep -n "window.NOVA\|globalThis.NOVA\|NOVA_FOX3 =" ~/nf-ee1522/builds/demo101/game3.js | head
