#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
for wt in ~/nf-ship-ee1456 ~/nf-a2-monster; do echo "== $wt demo92:"; ls -d $wt/builds/demo92 2>&1; done
echo "=== files ==="; ls
echo "=== world tables 500-560 ==="; sed -n '500,560p' world.js
echo "=== rises helpers ==="; grep -n "Rises\|huskRises\|braceholdRises\|undercutRises\|flickerRises" world.js
echo "=== rise selection ==="; grep -n "_createScroll" world.js | head
