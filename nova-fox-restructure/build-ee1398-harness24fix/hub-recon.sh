#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== ls-remote exo ==="
git ls-remote origin exo
echo "=== fetch ==="
git fetch origin exo 2>&1
echo "fetch_exit=$?"
echo "=== HEAD ==="
git rev-parse HEAD
git rev-parse origin/exo
echo "=== status ==="
git status --porcelain
echo "status_done"
echo "=== log -3 ==="
git log --oneline -3
echo "=== demo dirs ==="
ls -d builds/demo77 builds/demo78 builds/demo79 2>&1
echo "=== demo78 index sha + NF_SHIP_EE ==="
sha256sum builds/demo78/index.html
grep -c "NF_SHIP_EE:1390" builds/demo78/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo78/index.html | head -5
echo "=== touch crossing section demo78 (1390-1460) ==="
sed -n '1390,1460p' builds/demo78/cdp_test3.mjs
