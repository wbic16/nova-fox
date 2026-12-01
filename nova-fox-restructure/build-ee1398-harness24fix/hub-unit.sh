#!/bin/bash
set +e
cd ~/nf-repo/builds/demo79 || exit 1
echo "=== node test3.mjs (demo79) ==="
node test3.mjs > /tmp/unit1398.txt 2>&1
echo "unit_exit=$?"
tail -n 15 /tmp/unit1398.txt
echo "=== counts grep ==="
grep -E "passed|failed" /tmp/unit1398.txt | tail -n 5
wc -l /tmp/unit1398.txt
