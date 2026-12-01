#!/bin/bash
cd ~/nf-repo/builds/demo126 || exit 1
echo "=== identity exports"
grep -n "^export" identity.js
echo "=== game3 identity usage"
grep -n "identity\|Identity\|playerId\|issueIdentity\|IDENT" game3.js | head -n 250
echo "=== page3 board purse identity"
grep -n -i "identity\|purse\|board\|home\|account\|coordinate" page3.html | head -n 250
echo "=== test identity"
grep -n "identity\|playerIdFor\|issueIdentity" test3.mjs | head -n 150
