#!/bin/bash
T=~/nf-repo/builds/demo46
head -40 "$T/test3.mjs"
echo ---BACKEND---
grep -n "geoCoord\|tunnelCoord\|gravityCoord" "$T/game3.js" | head -20
echo ---BOOT-READBACK---
grep -n "reconcileGeometry\|geoRows\|applyGeometry" "$T/game3.js" | head -20
echo ---HOOKS---
grep -n "geoState\|geoBlockAt\|tunnelsState\|window\.__\|probeHooks\|__nf" "$T/game3.js" | head -20
echo ---JENKINS-REST---
grep -l "createItem\|builders" ~/*.sh 2>/dev/null | head -5
