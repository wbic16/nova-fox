#!/bin/bash
cd ~/nf-repo || exit 1
ls engine/integration | head
diff -q engine/integration/game3.js builds/demo42/game3.js && echo "game3 SAME as demo42" || echo "game3 DIFFERS from demo42"
diff -q engine/integration/world.js builds/demo42/world.js && echo "world SAME" || echo "world DIFFERS"
git log --oneline -2 -- engine/integration | cat
git status --porcelain engine/integration builds/demo42 | head -5
echo "== area demo43 engine/integration =="
diff -q ~/nf-env/areas/demo43/engine/integration/game3.js ~/nf-env/areas/demo43/builds/demo43/game3.js && echo SAME || echo DIFFERS
