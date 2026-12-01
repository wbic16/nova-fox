#!/bin/bash
set +e
cd ~/nf-repo/builds/demo95 || exit 9
echo "=== game3 hurt/morph 320-370 ==="; sed -n '320,370p' game3.js
echo "=== game3 mesh stratum+thicket 4700-4840 ==="; sed -n '4700,4840p' game3.js
echo "=== test3 stratum section 6560-6815 ==="; sed -n '6560,6815p' test3.mjs
