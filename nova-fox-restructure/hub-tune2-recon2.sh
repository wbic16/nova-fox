#!/bin/bash
cd ~/nf-repo || exit 1
git show a4cda5f -- builds/demo73/world.js > ~/tune2-a4-world.diff
git show a4cda5f -- builds/demo73/test3.mjs > ~/tune2-a4-test.diff
wc -l ~/tune2-a4-world.diff ~/tune2-a4-test.diff
echo "=== WORLD DIFF ==="
cat ~/tune2-a4-world.diff
