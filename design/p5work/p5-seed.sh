#!/bin/bash
set -eu
A=~/nf-env/areas/p5realms/engine/integration
B=~/nf-repo/builds/demo46
# seed the working tree from the demo46 stack tree (P-1 + P-2 landed)
rsync -a --delete --exclude 'assets' "$B"/ "$A"/
mkdir -p "$A/assets"
rsync -a "$B/assets/" "$A/assets/" >/dev/null 2>&1 || cp -a "$B/assets/." "$A/assets/"
diff -q "$A/world.js" "$B/world.js" && echo SEED-OK
ls "$A" | head -8
