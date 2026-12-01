#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
N=$(grep -n 'telling door\|idea door (demo23)\|player ideas (demo23)\|ideas (demo23)' test3.mjs | head -1 | cut -d: -f1)
echo "idea section near: $N"
sed -n "$((N-7)),$((N+2))p" test3.mjs
