#!/bin/bash
cd ~/nf-ee1427 || exit 1
echo "=== BFS probe vs demo86 (in ~/nf-repo, read-only) ==="
node /home/wbic16/probe-bfs.mjs /home/wbic16/nf-repo/builds/demo86; echo "probe86 exit=$?"
echo "=== BFS probe vs demo88 PRE-FIX (copy of demo86) ==="
node /home/wbic16/probe-bfs.mjs /home/wbic16/nf-ee1427/builds/demo88; echo "probe88pre exit=$?"
echo "=== baseline suite demo88 ==="
cd ~/nf-ee1427/builds/demo88 && timeout 1200 node test3.mjs > /home/wbic16/baseline-suite.out 2>&1; echo "suite exit=$?"
tail -n 5 /home/wbic16/baseline-suite.out
grep -c "^  ok" /home/wbic16/baseline-suite.out; grep "^FAIL" /home/wbic16/baseline-suite.out | head
