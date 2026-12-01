#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
cp world.js /tmp/world-fixed.js
sha256sum world.js /tmp/world-fixed.js
cp ~/nf-ship-ee1743/builds/demo170/world.js world.js
sha256sum world.js ~/nf-ship-ee1743/builds/demo170/world.js
grep -c "GUARDIAN_BODY_HALF_BLOCKS" world.js || echo "constant absent (unfixed world restored)"
python3 build3.py > /tmp/build-recap2.log 2>&1; echo "build_exit=$?"
python3 build3.py --lite > /tmp/build-lite-recap2.log 2>&1; echo "build_lite_exit=$?"
node test3.mjs > /tmp/unit-recap2-prefix.log 2>&1; echo "unit_prefix_exit=$?"
tail -2 /tmp/unit-recap2-prefix.log
grep -n "fgame114" /tmp/unit-recap2-prefix.log
echo "== non-fgame114 FAILs =="
grep -n "FAIL" /tmp/unit-recap2-prefix.log | grep -v fgame114 || echo "none"
