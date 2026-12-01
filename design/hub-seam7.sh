#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
N=$(grep -n 'scheme preference (demo19)\|control schemes (demo19)\|demo19' test3.mjs | awk -F: '$1>100' | head -1 | cut -d: -f1)
echo "scheme section near: $N"
sed -n "$((N-7)),$((N+2))p" test3.mjs
