#!/bin/bash
set -u
grep -B5 'SyntaxError' /tmp/build146.log | head -30
cd ~/nf-audio-wt/builds/demo146 || exit 10
ls -la .lite-module-check.mjs _built_module3.mjs 2>/dev/null
node --check _built_module3.mjs && echo 'FULL module parses'
tail -c 400 _built_module3.mjs
