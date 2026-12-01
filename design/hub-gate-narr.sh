#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
node --check test3.mjs && node --check cdp_test3.mjs && node --check game3.js && python3 -m py_compile build3.py && echo SYNTAX-OK
python3 build3.py
sha256sum index.html
grep -c 'aperture shift' index.html; grep -o 'NF_SHIP_EE:[0-9]*' index.html
node test3.mjs 2>&1 | tail -1
