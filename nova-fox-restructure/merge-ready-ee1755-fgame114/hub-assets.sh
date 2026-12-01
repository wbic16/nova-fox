#!/bin/bash
set +e
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "ship_demo170_assets:"; ls ~/nf-ship-ee1743/builds/demo170/assets/1743 2>&1 | head -20
echo "demo171_assets:"; ls ~/nf-build-ee1747/builds/demo171/assets/1743 2>&1 | head -20
diff -rq ~/nf-ship-ee1743/builds/demo170/assets/1743 ~/nf-build-ee1747/builds/demo171/assets/1743 2>&1 | head -100
echo "assets_1743_diff_count=$(diff -rq ~/nf-ship-ee1743/builds/demo170/assets/1743 ~/nf-build-ee1747/builds/demo171/assets/1743 2>&1 | wc -l)"
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo DONE
