#!/bin/bash
set -u
cd ~/nf-build-ee1747
git diff -- builds/demo171/world.js > /tmp/world-fix.patch; wc -l /tmp/world-fix.patch
git checkout -- builds/demo171/world.js
grep -c "GUARDIAN_BODY_HALF_BLOCKS" builds/demo171/world.js || echo "constant gone (unfixed)"
cd builds/demo171
python3 build3.py > /tmp/build-recap.log 2>&1; echo "build_exit=$?"
python3 build3.py --lite > /tmp/build-lite-recap.log 2>&1; echo "build_lite_exit=$?"
node test3.mjs > /tmp/unit-recap-prefix.log 2>&1; echo "unit_prefix_exit=$?"
tail -2 /tmp/unit-recap-prefix.log
grep -n "fgame114" /tmp/unit-recap-prefix.log
grep -n "FAIL" /tmp/unit-recap-prefix.log | grep -v fgame114 | head -5 || echo "no non-fgame114 FAILs"
