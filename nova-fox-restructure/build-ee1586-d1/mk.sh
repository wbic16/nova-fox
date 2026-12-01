#!/bin/bash
set -e
cd /home/wbic16/nf-repo
echo "=== baseline unit demo114 ==="
cd builds/demo114
node test3.mjs 2>&1 | tail -3
cd /home/wbic16/nf-repo
git worktree add /home/wbic16/nf-d1-ee1586 -b ee1586-dopamine-d1 dd3e97fdecd70805c20e58300d44e32f2e58b694
cp -a builds/demo114 /home/wbic16/nf-d1-ee1586/builds/demo115
ls /home/wbic16/nf-d1-ee1586/builds/demo115 | head
grep -c 'NF_SHIP_EE:' /home/wbic16/nf-d1-ee1586/builds/demo115/index.html || true
grep -o 'NF_SHIP_EE:[0-9]*' /home/wbic16/nf-d1-ee1586/builds/demo115/index.html | head
