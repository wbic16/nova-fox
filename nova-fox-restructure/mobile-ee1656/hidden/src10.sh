#!/bin/bash
cd ~/nf-ship-ee1654/builds/demo153 || exit 1
grep -n "page3" build3.py | head
grep -n "\.overlay {" index.html page3.html
sed -n "$(grep -n '\.overlay {' page3.html | head -1 | cut -d: -f1),+3p" page3.html
echo "=== touch2 ==="
cat ~/nf-mobile-diag/touch2.log 2>/dev/null
for f in ~/nf-mobile-diag/shots/touchprobe-*.json; do echo "--- $f"; cat "$f" 2>/dev/null; done
