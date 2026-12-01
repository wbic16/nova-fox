#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; git log --oneline -1; git status --porcelain | head
if [ -e builds/demo21 ]; then echo "ERROR demo21 already exists"; exit 3; fi
cp -a builds/demo20 builds/demo21
echo "=== VERIFY COPY ==="
sha256sum builds/demo20/index.html builds/demo21/index.html
ls -l builds/demo21/index.html
grep -c "NF_SHIP_EE:950" builds/demo21/index.html || true
grep -n "const PORT" builds/demo21/cdp_test3.mjs
echo "=== DONE ==="
