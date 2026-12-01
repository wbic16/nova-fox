#!/bin/bash
set -e
cd ~/nf-env/areas/demo43
rsync -a --delete builds/demo43/ engine/integration/
bash ~/nf-env/bin/nf-unit.sh demo43 2>&1 | tail -2
cd engine/integration
echo "== BLOCK usage in game3 =="
grep -c "BLOCK\." game3.js
echo "== test3 tail =="
tail -30 test3.mjs
echo "== tunnel pins sample =="
grep -n "resolveTunnels" test3.mjs | head -3
