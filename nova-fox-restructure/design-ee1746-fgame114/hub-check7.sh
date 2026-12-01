#!/bin/bash
set +e
D=~/nf-ship-ee1743/builds/demo170
W=$D/world.js; T=$D/test3.mjs
echo "=== guardian fight tick 3350-3650 ==="; sed -n '3350,3650p' "$W"
echo "=== test 9800-9950 (wall pin?) ==="; sed -n '9800,9950p' "$T"
