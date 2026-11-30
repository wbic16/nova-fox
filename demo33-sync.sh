#!/bin/bash
set -e
A=~/nf-env/areas/demo33
cd $A/engine/integration && python3 build3.py 2>&1 | tail -1
cd $A/builds/demo34 && python3 build3.py 2>&1 | tail -1
mkdir -p ~/nf-repo/builds/demo34
rsync -a --delete --exclude '.git' $A/builds/demo34/ ~/nf-repo/builds/demo34/
echo "synced: $(ls ~/nf-repo/builds/demo34 | wc -l) entries; index $(stat -c%s ~/nf-repo/builds/demo34/index.html) bytes"
diff -q $A/engine/integration/game3.js $A/builds/demo34/game3.js && echo "trees identical (game3)"
diff -q $A/engine/integration/world.js $A/builds/demo34/world.js && echo "trees identical (world)"
diff -q $A/engine/integration/test3.mjs $A/builds/demo34/test3.mjs && echo "trees identical (test3)"
