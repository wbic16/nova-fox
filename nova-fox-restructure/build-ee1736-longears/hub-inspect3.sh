#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
echo "=== world 490-600 ==="; sed -n '490,600p' world.js
echo "=== world _monsterMove 2744-2900 ==="; sed -n '2744,2905p' world.js
