#!/bin/bash
set +e
P=~/nf-producer-ee1640-f98fresh/builds/demo146/cdp_test3.mjs
echo "=== CDP LINES 1-330 (preamble/boot/helpers) ==="
sed -n '1,330p' $P
echo "=== CDP LINES 780-960 (standing door + faceTheRing) ==="
sed -n '780,960p' $P
echo "=== CDP TAIL (last 40 lines) ==="
tail -40 $P
echo "=== how harness is invoked (jenkins/job hints) ==="
grep -n "process.argv\|PORT\|http\|chrom\|CHROME\|serve" $P | head -30
ls ~/nf-producer-ee1640-f98fresh/builds/demo146/ | head -40
