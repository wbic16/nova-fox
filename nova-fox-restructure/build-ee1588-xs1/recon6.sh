#!/bin/bash
cd ~/nf-repo/builds/demo116 || exit 1
head -n 60 game3.js
echo "=== ls build ==="; ls | grep -i build
echo "=== test game read ==="; grep -n "readFileSync.*game3\|const game" test3.mjs | head
grep -n "build3\|_built_module" test3.mjs | head
