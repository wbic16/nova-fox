D=/home/wbic16/nf-ship66/builds/demo66
grep -n "snare" "$D/world.js" "$D/game3.js" | head -40
sed -n '1278,1345p' "$D/world.js"
