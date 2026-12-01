#!/bin/bash
set +e
STAMP=9df44ecd720a8c34889b5d2a40f099b89de9aa13
cd ~/nf-repo
echo "-- page3 NF lines --"
git show $STAMP:builds/demo162/page3.html | grep -n "NF_SHIP_EE" | head -20
echo "-- page3 title --"
git show $STAMP:builds/demo162/page3.html | grep -o "<title>[^<]*</title>" | head -3
echo "-- files in demo162 containing other NF_SHIP_EE values --"
git grep -l "NF_SHIP_EE:" $STAMP -- builds/demo162 | while read f; do echo "FILE $f"; git show $STAMP:$f | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c; done
echo "-- _built_module3 NF --"
git show $STAMP:builds/demo162/_built_module3.mjs 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
echo "done2"
