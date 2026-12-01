#!/bin/bash
set -u
echo "=== HOST/TIME ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime
cd /home/wbic16/nf-repo || { echo NF_REPO_MISSING; exit 0; }
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
git log --oneline -5 origin/exo
echo "=== DEMO66 FILES ==="
ls builds/demo66/ | head -60
echo "=== MONSTER GREP game sources ==="
for f in builds/demo66/*.js builds/demo66/*.mjs; do [ -f "$f" ] && echo "--- $f $(wc -c < "$f")"; done
grep -n -i "monster" builds/demo66/game3.js | head -120
echo "=== MONSTER DEFS ==="
grep -n -i "MONSTER\|monsters\s*=\|kind.*monster\|species" builds/demo66/world.js builds/demo66/game3.js 2>/dev/null | head -160
echo "=== REALMS ==="
grep -n -i "realm" builds/demo66/world.js | head -80
echo "=== DROPS / ECONOMY ==="
grep -n -i "drop" builds/demo66/game3.js builds/demo66/world.js builds/demo66/economy.js 2>/dev/null | head -80
echo "=== TEST monster names ==="
grep -n -i "monster" builds/demo66/test3.mjs | head -100
echo "=== STAGING ==="
timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>&1 | sort | uniq -c' 2>&1; echo "awsbox_exit=$?"
echo "=== DONE ==="
