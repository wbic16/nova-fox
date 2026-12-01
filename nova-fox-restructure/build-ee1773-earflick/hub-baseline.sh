#!/bin/bash
cd ~/nf-build-ee1773/builds/demo175 || exit 9
node test3.mjs > /tmp/ee1773-baseline.txt 2>&1; echo "unit-exit:$?"
tail -20 /tmp/ee1773-baseline.txt
grep -E 'passed|failed' /tmp/ee1773-baseline.txt | tail -5
ls
