#!/bin/bash
echo "== install.sh smoke insert =="
find ~/nf-repo/engine -name "install.sh" | head -2
grep -rn "insert" ~/nf-repo/engine/backend/fox-launch/install.sh 2>/dev/null | head -8
echo "== token files on hub (names only) =="
ls ~/nova-fox-secrets/ 2>/dev/null | head
find ~ -maxdepth 3 -iname "*token*" -not -path "*/node_modules/*" -not -path "*/.cache/*" 2>/dev/null | head -15
echo "== game hooks for backend state =="
cd ~/nf-env/areas/demo43/engine/integration
grep -n "tunnelsState\|ecoState\|backendState\|NOVA_FOX3 = \|window.NOVA_FOX3" game3.js | head -12
echo "== flush: token use =="
sed -n '1388,1420p' game3.js
