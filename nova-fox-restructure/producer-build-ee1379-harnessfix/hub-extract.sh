#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== walkThroughRift 140-175 ==="; sed -n '140,175p' cdp_test3.mjs
echo "=== crossHomeToNova ==="
grep -n "crossHomeToNova" cdp_test3.mjs
S=$(grep -n "async function crossHomeToNova\|const crossHomeToNova\|function crossHomeToNova" cdp_test3.mjs | head -1 | cut -d: -f1); echo start=$S
if [ -n "$S" ]; then sed -n "${S},$((S+90))p" cdp_test3.mjs; fi
echo "=== touch preamble 1340,1400 ==="; sed -n '1340,1400p' cdp_test3.mjs
