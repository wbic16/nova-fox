#!/bin/bash
set -u
cd ~/nf-repo || exit 1
echo "=== merged test3 from SKYSSO marker to EOF ==="
sed -n '5260,5450p' ~/nf-a2-skysso/builds/demo69/test3.mjs
echo "=== EOF marker ==="
wc -l ~/nf-a2-skysso/builds/demo69/test3.mjs
echo "=== build3 lines 400-510 (demo68) ==="
git show 6931bc2:builds/demo68/build3.py | sed -n '400,510p'
