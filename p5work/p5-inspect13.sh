#!/bin/bash
T=~/nf-repo/builds/demo46
echo ---GAME3-BACKEND---
sed -n '1160,1195p' "$T/game3.js"
echo ---GAME3-BOOT---
sed -n '1450,1500p' "$T/game3.js"
echo ---GAME3-RECONCILE---
sed -n '1670,1715p' "$T/game3.js"
echo ---GAME3-HOOKS---
sed -n '8700,8735p' "$T/game3.js"
echo ---BUILD3-USAGE---
grep -n "argv\|usage\|--lite" "$T/build3.py" | head -12
