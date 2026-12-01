#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== REALMS / realm enumeration in world.js demo79 vs demo80 ==="
grep -n "REALMS\|workshop\|Workshop" builds/demo79/world.js | head -n 80; echo "---80 world---"; grep -n "REALMS\|workshop\|Workshop" builds/demo80/world.js | head -n 120
echo "=== REALMS definition both ==="
grep -n "REALMS *=" builds/demo79/world.js builds/demo80/world.js
for v in 79 80; do echo "--- demo$v REALMS block ---"; awk '/const REALMS|REALMS *=/{p=NR} p&&NR>=p&&NR<=p+40' builds/demo$v/world.js; done
echo "=== Hall / Keeper in world+game demo79/80 ==="
grep -n "Hall\|Keeper\|hall" builds/demo79/world.js | head -n 60; echo "---80---"; grep -n "Hall\|Keeper\|hall" builds/demo80/world.js | head -n 60
grep -n "Hall\|Keeper" builds/demo79/game3.js | head -n 60; echo "---80 game---"; grep -n "Hall\|Keeper" builds/demo80/game3.js | head -n 80
echo "=== cdp fox vision + carve sections (demo80, identical cdp to demo79?) ==="
sha256sum builds/demo79/cdp_test3.mjs builds/demo80/cdp_test3.mjs
grep -n "fox vision\|deep room\|Keeper\|veer probe\|slope probe\|carve" builds/demo80/cdp_test3.mjs
echo "=== cdp fox vision block ==="
awk '/fox vision/{print NR": "$0}' builds/demo80/cdp_test3.mjs
grep -n "fox vision" builds/demo80/cdp_test3.mjs | head -1
sed -n '1050,1250p' builds/demo80/cdp_test3.mjs
echo "=== cdp carve block search ==="
grep -n "veer\|slope probe" builds/demo80/cdp_test3.mjs
