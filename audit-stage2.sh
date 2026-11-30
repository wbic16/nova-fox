#!/bin/bash
# Stage 2: feature markers in shipped build (== live bytes, verified identical stage 1)
set -u
cd ~/nf-repo || exit 1
F=builds/demo20/index.html
L=/tmp/fox-live-hub.html
markers=(
"NF_SHIP_EE:974"
"NFG-"
"gumroad"
"redeem"
"leaderboard"
"flux"
"War Lance"
"Deep Stone"
"1.1.1/1.1.5/1.1.1"
"1.1.1/1.1.6/1.1.1"
"1.1.1/1.1.7/1.1.1"
"grav|"
"wooz"
"GRAVITY INVERSION"
"reticulating splines"
"charging batteries"
"formCoord"
"Fox Vision"
"rift-straight"
"runall"
"Open to LAN"
"Save the world"
"speedrun"
"earlier Fox"
"aperture shift"
"Wake up, Fox"
"AWEF"
"nf.scheme"
"ideaCoord"
"STRIKE"
"disc"
)
printf "%-28s %8s %8s\n" "MARKER" "SHIPPED" "LIVE"
for m in "${markers[@]}"; do
  a=$(grep -c -F "$m" "$F" || true)
  b=$(grep -c -F "$m" "$L" || true)
  printf "%-28s %8s %8s\n" "$m" "$a" "$b"
done
echo "=== demo19 tree ==="
ls builds/demo19/ | head
echo "=== testclient ==="
ls testclient/ 2>/dev/null | head -20 || echo "no testclient dir at repo root"
find . -maxdepth 2 -name "*testclient*" -o -maxdepth 2 -name "*TESTCLIENT*" | head
echo "=== demo22 present? ==="
ls builds/ | grep demo22 || echo "no demo22 dir yet"
ls engine/ | head -30
