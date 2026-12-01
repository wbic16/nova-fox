#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
echo "=== delta realm def ==="; grep -n '"delta"\|id: "delta"\|delta:' world.js | head; grep -n "Delta Wood" world.js | head
echo "=== REALMS delta line ==="; grep -n "delta" world.js | head -30
echo "=== flicker pack/spit/snare tests ==="; grep -n "flicker:.*pack\|flicker:.*spit\|flicker:.*snare\|flicker:.*shared\|flicker:.*memory\|flicker:.*guard\|flicker:.*visible\|flicker:.*phase" test3.mjs | head -30
echo "=== surface pack tests ==="; grep -n "pack:" test3.mjs | head -20
