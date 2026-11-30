#!/bin/bash
# s2b-verify1.sh — inspect edited regions + syntax-check.
set -u
D=~/nf-env/areas/s2bgate/engine/integration
cd "$D" || exit 1
echo "== leg gate + legs =="
grep -n 'nfLegGate\|gated: true' game3.js
sed -n '/^function nfLegGate/,/^}/p' game3.js
echo "== runner refusal =="
grep -n 'REFUSED' game3.js
echo "== syntax =="
node --check game3.js && echo "game3.js parses"
node --check test3.mjs && echo "test3.mjs parses"
node --check cdp_test3.mjs && echo "cdp_test3.mjs parses"
echo "== test3 S-2/S-2b blocks =="
sed -n '/console gate (S-2)/,/^}/p' test3.mjs | head -30
sed -n '/console gate (S-2b)/,/^}/p' test3.mjs | head -30
