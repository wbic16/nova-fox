#!/bin/bash
cd ~/nf-build-ee1761/builds/demo173 || exit 9
sed -n "$(grep -n '  noise(' game3.js | head -1 | cut -d: -f1),+20p" game3.js
grep -n 'master' game3.js | head -10
