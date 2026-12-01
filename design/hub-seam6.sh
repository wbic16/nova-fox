#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
N=$(grep -n 'banter' test3.mjs | grep -i 'demo17\|hundred\|trigger' | head -1 | cut -d: -f1)
echo "banter section header near: $N"
sed -n "$((N-8)),$((N+2))p" test3.mjs
