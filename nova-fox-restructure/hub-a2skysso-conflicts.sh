#!/bin/bash
set -u
cd ~/nf-a2-skysso/builds/demo69 || exit 1
for f in lite.html test3.mjs assets/1207/manifest.json; do
  echo "######## $f ########"
  grep -n -B4 -A40 '^<<<<<<<' "$f" | head -n 300
done
