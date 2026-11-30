#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
for f in build3.py game3.js page3.html test3.mjs cdp_test3.mjs; do
  echo "########## $f ##########"
  awk '/^<<<<<<</{show=1} show{print NR": "$0} /^>>>>>>>/{show=0}' $f | head -46
done
