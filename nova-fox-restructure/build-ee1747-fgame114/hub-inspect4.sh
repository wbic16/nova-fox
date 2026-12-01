#!/bin/bash
set -u
T=~/nf-build-ee1747/builds/demo171/test3.mjs
W=~/nf-build-ee1747/builds/demo171/world.js
echo "=== test F96 block 9698-9950 ==="; sed -n '9698,9950p' "$T"
echo "=== guardianTick ==="; sed -n '3437,3560p' "$W"
