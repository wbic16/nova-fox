#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
echo "=== tick monster driver 2420-2660 ==="; sed -n '2420,2660p' world.js
