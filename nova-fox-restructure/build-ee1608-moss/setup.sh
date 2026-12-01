#!/bin/bash
set +e
cd ~/nf-repo || exit 9
git fetch origin 2>&1 | tail -2
echo "HEAD=$(git rev-parse HEAD)"
if [ -d ~/nf-moss-ee1608 ]; then echo "WORKTREE EXISTS ALREADY"; else
  git worktree add ~/nf-moss-ee1608 -b ee1608-moss exo 2>&1 | tail -3
fi
cd ~/nf-moss-ee1608 || exit 9
echo "WT_HEAD=$(git rev-parse HEAD) BRANCH=$(git rev-parse --abbrev-ref HEAD)"
cp -a builds/demo126 builds/demo127 && echo CP_OK
echo "=== pre-edit build probe (full build3.py) in demo127 ==="
(cd builds/demo127 && python3 build3.py > /tmp/probe127.log 2>&1; echo "probe_exit=$?")
cat /tmp/probe127.log
sha256sum builds/demo127/index.html builds/demo126/index.html
wc -c builds/demo127/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo127/index.html | sort | uniq -c
echo "=== baseline unit demo127 (pre-edit) ==="
(cd builds/demo127 && node test3.mjs > /tmp/base127.log 2>&1; echo "base_exit=$?")
tail -4 /tmp/base127.log
