#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
echo "=== test 8705-8770 ==="; sed -n '8705,8770p' test3.mjs
echo "=== world stalk/hunt driver 3360-3500 ==="; sed -n '3360,3500p' world.js
echo "=== world search 3070-3115 ==="; sed -n '3070,3115p' world.js
