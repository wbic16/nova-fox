#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
sed -n "$(grep -n 'function cuteMotion' game3.js | cut -d: -f1),+20p" game3.js
grep -n "cuteMotion" test3.mjs | head
