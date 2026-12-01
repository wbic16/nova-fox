#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo '=== demo13 menu machinery present? ==='
grep -c 'openMenu\|toggleMenu\|menuOpen\|worldToPhext\|phextImplode' game3.js world.js
grep -n 'Escape' game3.js | head -8
grep -n 'Save the world\|Open to LAN\|Merge the local game' game3.js page3.html | head -8
echo '=== syntax check ==='
node --check game3.js && node --check world.js && node --check test3.mjs && node --check cdp_test3.mjs && echo SYNTAX-OK
echo '=== unit ==='
node test3.mjs 2>&1 | tail -1
