#!/bin/bash
set -u
D=~/nf-build-ee1710/builds/demo163
echo "=== pursuit 11440,11560 ==="; sed -n '11440,11560p' "$D/test3.mjs"
echo "=== f51-9 12290,12400 ==="; sed -n '12290,12400p' "$D/test3.mjs"
