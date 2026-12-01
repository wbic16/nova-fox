#!/bin/bash
~/nf-env/bin/nf-area.sh create p5base 2>&1 | tail -3
~/nf-env/bin/nf-area.sh port p5base
# seed the pristine demo46 tree into the area's integration dir
SRC=~/nf-repo/builds/demo46
DST=$(~/nf-env/bin/nf-area.sh path p5base)/engine/integration
echo "dst: $DST"
ls "$DST" | head -3
cp -a "$SRC"/. "$DST"/
diff -q "$SRC/world.js" "$DST/world.js" && echo "world.js SEED-OK"
diff -q "$SRC/game3.js" "$DST/game3.js" && echo "game3.js SEED-OK"
