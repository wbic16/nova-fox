#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===TIME EE==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -20
echo "demo92_present:"; ls -d builds/demo92 2>&1
echo "demo93_present:"; ls -d builds/demo93 2>&1
echo "cdp_sha=$(sha256sum builds/demo92/cdp_test3.mjs | cut -d' ' -f1)"
echo "index_sha=$(sha256sum builds/demo92/index.html | cut -d' ' -f1)"
echo "stamp_count=$(grep -o 'NF_SHIP_EE:' builds/demo92/index.html | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo92/index.html | head -5
echo "===CDP CROSSHOME 120-260==="
awk 'NR>=120 && NR<=260 {printf "%d: %s\n", NR, $0}' builds/demo92/cdp_test3.mjs
echo "===PORTAL / RIFT STATE game3==="
grep -n "portalState\|riftLink\|state.rift\|nfConsole\|isOpen\|movement.*scheme\|scheme" builds/demo92/game3.js | head -n 200
echo "===PORTALSTATE DEF==="
awk 'NR>=13040 && NR<=13180 {printf "%d: %s\n", NR, $0}' builds/demo92/game3.js
echo "===CDP SCHEME / CONSOLE GREP==="
grep -n "portalState\|riftLink\|nfConsole\|isOpen\|scheme\|WASD\|AWEF" builds/demo92/cdp_test3.mjs | head -n 200
echo "===GAME RIFT OBJECT==="
grep -n "showRiftEnd\|state.riftLink *=\|riftLink =" builds/demo92/game3.js | head -n 80
