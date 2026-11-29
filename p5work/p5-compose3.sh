#!/bin/bash
echo "=== P-4 game3 delta content, lines 1160-1195 region (diff with context):"
diff -U2 ~/nf-repo/builds/demo43/game3.js ~/nf-repo/builds/demo44/game3.js | sed -n '/@@ -116[0-9]/,/@@ -1[2-9]/p' | head -40
echo "=== P-5 game3 delta content, same region:"
diff -U2 ~/nf-repo/builds/demo46/game3.js ~/nf-env/areas/p5realms/engine/integration/game3.js | sed -n '1,60p'
