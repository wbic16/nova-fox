#!/bin/bash
set -u
D=~/nf-build-ee1721/builds/demo165
sed -n '1,40p' $D/game3.js
echo "=== build3 head ==="
grep -n "world\|game3\|import" $D/build3.py | head -n 60
