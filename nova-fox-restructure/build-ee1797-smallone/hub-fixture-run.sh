#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
python3 /tmp/hub-fixture.py
node --check test3.mjs && echo "node --check OK"
node test3.mjs 2>&1 | tail -3
echo "=== failing smallone pins ==="
node test3.mjs 2>&1 | grep -c "^FAIL"
node test3.mjs 2>&1 | grep "^FAIL" | head -60
