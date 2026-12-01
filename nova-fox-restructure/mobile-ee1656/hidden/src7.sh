#!/bin/bash
cd ~/nf-ship-ee1654/builds/demo153 || exit 1
echo "=== HTML 828-975 ==="
sed -n '828,975p' index.html
echo "=== driver log ==="
cat ~/nf-mobile-diag/run.log 2>/dev/null
ls -la ~/nf-mobile-diag/shots/ 2>/dev/null
