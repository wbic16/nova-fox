#!/bin/bash
~/nf-env/bin/nf-area.sh create p5realms
A=~/nf-env/areas/p5realms/engine/integration
B=~/nf-repo/builds/demo46
echo ---EI-VS-DEMO46---
diff -q "$A/world.js" "$B/world.js" && echo world.js SAME || echo world.js DIFF
diff -q "$A/game3.js" "$B/game3.js" && echo game3.js SAME || echo game3.js DIFF
diff -q "$A/test3.mjs" "$B/test3.mjs" && echo test3.mjs SAME || echo test3.mjs DIFF
echo ---DEMO44-WORLD-DIFF-VS-46---
diff ~/nf-repo/builds/demo46/world.js ~/nf-repo/builds/demo44/world.js | head -40
echo ---P3-AREA---
ls ~/nf-env/areas/p3/engine/integration/ 2>/dev/null | head -5
diff -q ~/nf-env/areas/p3/engine/integration/world.js "$B/world.js" && echo p3 world.js SAME-as-46 || echo p3 world.js DIFF
echo ---JENKINS-HELPERS---
ls ~/ | grep -i -E "japi|jenkins|hub-" 
grep -rl "ldap-credentials" ~/ --include="*.sh" 2>/dev/null | head
