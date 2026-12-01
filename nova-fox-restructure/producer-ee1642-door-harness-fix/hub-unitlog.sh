#!/bin/bash
set +e
echo "--- unit147.log: line count + head ---"
wc -l /tmp/p1642/unit147.log
echo "--- last 60 lines ---"
tail -60 /tmp/p1642/unit147.log
echo "--- FAIL lines ---"
grep -n "^FAIL\|Error\|error" /tmp/p1642/unit147.log | head -20
echo "--- control: does demo146 unit pass in the producer worktree right now? ---"
cd ~/nf-producer-ee1640-f98fresh/builds/demo146 || exit 1
node test3.mjs > /tmp/p1642/unit146.log 2>&1; echo "unit146_exit=$?"
tail -3 /tmp/p1642/unit146.log
grep -E "passed|failed" /tmp/p1642/unit146.log | tail -2
