#!/bin/bash
set +e
cd ~/nf-repo || exit 1
F=builds/demo100/cdp_test3.mjs
echo "=== menu gate checks in demo100 harness ==="
grep -n "asks first\|keeping playing\|confirming starts over\|keeps the machine\|quit closes the menu" $F
START=$(grep -n "quit closes the menu" $F | head -1 | cut -d: -f1); echo "quit_line=$START"
sed -n "$((START-5)),$((START+55))p" $F
echo "=== check() definition ==="
sed -n '25,40p' $F
echo "=== key() definition ==="
grep -n "async function key\|function key" $F | head; L=$(grep -n "async function key" $F | head -1 | cut -d: -f1); [ -n "$L" ] && sed -n "${L},$((L+10))p" $F
echo "=== A2-HARNESS premise comment ==="
grep -n "4242" $F
echo "=== DONE ==="
