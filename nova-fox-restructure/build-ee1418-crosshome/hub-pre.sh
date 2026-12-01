#!/bin/bash
set +e
echo "now=$(date -Is) EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo81=$(test -d builds/demo81 && echo yes || echo no)"
echo "demo82=$(test -d builds/demo82 && echo yes || echo no)"
ls -d builds/demo* | sort -V | tail -3
awk 'NR>=155 && NR<=220 {printf "%d: %s\n", NR, $0}' builds/demo81/cdp_test3.mjs
