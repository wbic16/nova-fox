#!/bin/bash
set -u
cd ~/nf-wg8/builds/demo72 || exit 1
sed -n '860,975p' test3.mjs
echo "=== pins 2620,2720 ==="
sed -n '2620,2720p' test3.mjs
echo "=== RUN SUITE ==="
node test3.mjs > /tmp/wg8-suite1.txt 2>&1; echo "suite_exit=$?"
tail -5 /tmp/wg8-suite1.txt
grep -n "FAIL" /tmp/wg8-suite1.txt | head -40
