#!/bin/bash
set +e
cd ~/nf-repo || exit 9
for f in world.js game3.js test3.mjs; do echo "$f: $(diff builds/demo82/$f builds/demo85/$f | grep -c '^>') added / $(diff builds/demo82/$f builds/demo85/$f | grep -c '^<') removed"; done
echo "head_after=$(git rev-parse HEAD)"
sha256sum builds/demo85/index.html; ls -l builds/demo85/index.html builds/demo82/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo85/index.html | sort | uniq -c
