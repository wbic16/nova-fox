#!/bin/bash
set -u
cd /tmp/nf176w || exit 1
sec(){ echo; echo "##### $1 #####"; }
sec "mesa block tail 9080,9210"; sed -n '9080,9210p' test3.mjs
sec "nova realm seed name"; grep -n '"nova-prime"\|seed.*nova\|nova.*seed' world.js | head -8
grep -n "flicker: every scroll-open flicker" test3.mjs | head -3
grep -n "flickerRises(\"nova" test3.mjs | head -5
