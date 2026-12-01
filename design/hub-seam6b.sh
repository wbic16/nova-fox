#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
grep -n '^// ---.*banter\|^// ===.*BANTER\|banter (demo17)\|Joy.s banter' test3.mjs | head -4
N=$(grep -n 'banter' test3.mjs | awk -F: '$1>1650' | head -1 | cut -d: -f1)
echo "first banter mention after 1650: $N"
sed -n "$((N-9)),$((N+2))p" test3.mjs
