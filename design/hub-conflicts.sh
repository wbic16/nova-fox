#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
for f in game3.js world.js test3.mjs cdp_test3.mjs; do
  echo "########## $f ##########"
  awk '/^<<<<<<</{show=1} show{print NR": "$0} /^>>>>>>>/{show=0}' $f | head -80
done
