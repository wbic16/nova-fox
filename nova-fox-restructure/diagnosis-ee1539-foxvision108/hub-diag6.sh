#!/bin/bash
set +e
cd ~/nf-repo/builds/demo100 || exit 1
echo "=== DEEPER: familiar / subspace-range logic ==="
# Find all references the failing check uses: extract identifiers from its block (diag3 output guides)
grep -n "familiar" cdp_test3.mjs | head -100
echo "--- game3 familiarSeen etc full blocks ---"
for pat in familiarSeen foxVisionState monsterLit subspaceRange visionRange; do echo "PAT $pat"; grep -n "$pat" world.js game3.js cdp_test3.mjs; done
echo "--- world.js subspace object ---"
grep -n "subspace\|class Sub\|createSubspace\|SUB" world.js | head -120
echo "--- tick ---"
grep -n "tick" world.js | grep -i "sub\|650\|phase" | head -60
grep -n "650" world.js game3.js cdp_test3.mjs
echo "--- engagement ---"
grep -n "engaged" world.js | head -80
echo "=== DONE ==="
