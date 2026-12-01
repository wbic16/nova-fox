#!/bin/bash
# Nova Fox feature audit — stage 1: state, live hash, markers, reports inventory
set -u
cd ~/nf-repo || exit 1
echo "=== EE now ==="
python3 -c "import time; print((int(time.time())-1795327200)//420+1)"
echo "=== git ==="
git rev-parse --abbrev-ref HEAD
git log --oneline -3
git status --porcelain | head -20
echo "=== live fetch from hub ==="
curl -s --max-time 60 https://fox.phext.io/ -o /tmp/fox-live-hub.html
ls -l /tmp/fox-live-hub.html
sha256sum /tmp/fox-live-hub.html
echo "=== shipped build ==="
sha256sum builds/demo20/index.html
ls -l builds/demo20/index.html
echo "=== live == shipped? ==="
cmp -s /tmp/fox-live-hub.html builds/demo20/index.html && echo IDENTICAL || echo DIFFER
echo "=== builds present ==="
ls builds/
echo "=== reports present ==="
ls reports/ 2>/dev/null | head -60
echo "=== docs present ==="
ls docs/ | head -40
