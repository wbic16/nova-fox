#!/bin/bash
set +e
P=~/nf-producer-ee1640-f98fresh/builds/demo146
echo "=== CDP LINES 330-470 (boot/dismiss) ==="
sed -n '330,470p' $P/cdp_test3.mjs
echo "=== probe-1034.mjs head 120 ==="
sed -n '1,120p' $P/probe-1034.mjs
echo "=== probe-1034 length ==="
wc -l $P/probe-1034.mjs $P/probe-1037.mjs $P/probe-1023.mjs 2>/dev/null
