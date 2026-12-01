#!/bin/bash
set -e
cd ~/nf-repo
git fetch origin exo
git merge --ff-only FETCH_HEAD
git rev-parse HEAD
test ! -e builds/demo73 && echo "demo73 absent OK"
cp -a builds/demo72 builds/demo73
sha256sum builds/demo72/index.html builds/demo73/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo73/index.html | sort | uniq -c
cd builds/demo73 && python3 build3.py 2>&1 | tail -n 8
sha256sum index.html; stat -c '%s' index.html
grep -c 'NF_SHIP_EE:1319' index.html || true
node --check _built_module3.mjs && echo "module check OK"
node test3.mjs 2>&1 | tail -n 3
