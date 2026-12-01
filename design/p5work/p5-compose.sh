#!/bin/bash
A=~/nf-env/areas/p5realms/engine/integration
echo "=== P-4 delta regions (demo43->demo44 world.js), hunk headers:"
diff ~/nf-repo/builds/demo43/world.js ~/nf-repo/builds/demo44/world.js | grep -E "^[0-9]" | head -20
echo "=== P-3 delta regions (demo46 base -> p3 area world.js), hunk headers:"
diff ~/nf-repo/builds/demo46/world.js ~/nf-env/areas/p3/engine/integration/world.js | grep -E "^[0-9]" | head -20
echo "=== P-5 delta regions (demo46 base -> p5realms world.js), hunk headers:"
diff ~/nf-repo/builds/demo46/world.js $A/world.js | grep -E "^[0-9]" | head -30
echo "=== game3.js: P-4 hunks / P-3 hunks / P-5 hunks"
diff ~/nf-repo/builds/demo43/game3.js ~/nf-repo/builds/demo44/game3.js | grep -E "^[0-9]" | head -10
diff ~/nf-repo/builds/demo46/game3.js ~/nf-env/areas/p3/engine/integration/game3.js | grep -E "^[0-9]" | head -10
diff ~/nf-repo/builds/demo46/game3.js $A/game3.js | grep -E "^[0-9]" | head -10
echo "=== build:"
cd $A && python3 build3.py 2>&1 | tail -5
ls -la index.html lite.html | awk '{print $5, $9}'
