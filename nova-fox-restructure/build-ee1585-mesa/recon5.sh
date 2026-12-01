#!/bin/bash
cd ~/nf-repo/builds/demo114
grep -n 'kind === "bracehold"' game3.js | head
sed -n '4950,5040p' game3.js
echo "=== pale test hunter pace ==="
sed -n '7750,7950p' test3.mjs | grep -n "hunter\|pace\|snare\|stagePale\|gx=" 
sed -n '7820,7900p' test3.mjs
