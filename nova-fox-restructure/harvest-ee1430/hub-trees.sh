#!/bin/bash
set +e
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
ls -d ~/nf-* 2>/dev/null
for w in ~/nf-repo ~/nf-accel ~/nf-portal52 ~/nf-hallname ~/nf-ship-*; do [ -d "$w" ] && echo "== $w ==" && ls -d "$w"/builds/demo8* 2>/dev/null; done
echo "--- any demo83/84/85 anywhere under ~/nf-* (maxdepth 3) ---"
find ~/nf-* -maxdepth 3 -type d -name 'demo8[3-9]' 2>/dev/null | sort
find ~ -maxdepth 2 -type d -name 'nf-*' 2>/dev/null | sort
