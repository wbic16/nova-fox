#!/bin/bash
set -u
cd ~/nf-repo || exit 1
echo "=== build3.py head ==="
git show 6931bc2:builds/demo68/build3.py | head -n 120
echo "=== merge-file attempts dry? check file types ==="
for f in _built_module3.mjs assets/1207/nova-fox.phext assets/1207/nova-fox.phext.gz assets/1207/manifest.json economy.js; do echo "--- $f"; git show 74bc378:builds/demo69/$f | head -c 200 | od -c | head -5; done
