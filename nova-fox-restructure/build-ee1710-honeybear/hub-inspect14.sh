#!/bin/bash
set -u
D=~/nf-build-ee1710/builds/demo163
echo "=== stalker 3680,3760 ==="; sed -n '3680,3760p' "$D/test3.mjs"
echo "=== f96 9400,9500 ==="; sed -n '9400,9500p' "$D/test3.mjs"
