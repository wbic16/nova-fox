#!/bin/bash
echo "== ports registry =="
cat ~/nf-env/registry/ports.tsv 2>/dev/null
echo "== pre-existing builds/demo35 dirt =="
ls -la ~/nf-repo/builds/demo35/ 2>/dev/null | head -15
find ~/nf-repo/builds/demo35 -type f -newer ~/nf-repo/builds/demo34/build3.py 2>/dev/null | head -5
echo "== area demo33 layout =="
ls ~/nf-env/areas/demo33/ | head -20
echo "== area demo33 engine/integration =="
ls ~/nf-env/areas/demo33/engine/integration/ 2>/dev/null | head -30
echo "== does area have builds/? =="
ls ~/nf-env/areas/demo33/builds/ 2>/dev/null
echo "== integration vs builds/demo34 identical? =="
diff -q ~/nf-repo/engine/integration/game3.js ~/nf-repo/builds/demo34/game3.js && echo SAME-game3
diff -q ~/nf-repo/engine/integration/build3.py ~/nf-repo/builds/demo34/build3.py && echo SAME-build3
echo "== nf-area.sh usage =="
head -40 ~/nf-env/bin/nf-area.sh
