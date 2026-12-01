#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
grep -n "def stamp\|EE =\|EE=\|SHIP_EE\|NF_SHIP" build3.py | head -20
sed -n '320,395p' build3.py
echo "=== baseline suite ==="
node test3.mjs 2>&1 | tail -5
