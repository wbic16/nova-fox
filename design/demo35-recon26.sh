#!/bin/bash
A=/home/wbic16/nf-env/areas/demo35/engine/integration
echo "===== test3 structure ====="
grep -n 'function test\|^test(\|check(\|assert' $A/test3.mjs | head -15
echo "===== a monster-ish test sample ====="
grep -n 'monster\|guardian' $A/test3.mjs | head -15
echo "===== test3 head ====="
sed -n '1,45p' $A/test3.mjs
echo "===== test3 tail ====="
tail -20 $A/test3.mjs
