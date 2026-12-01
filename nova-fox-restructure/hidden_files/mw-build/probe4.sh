#!/bin/bash
cd ~/nf-repo
git merge-base --is-ancestor HEAD FETCH_HEAD && echo "HEAD is ancestor of FETCH_HEAD: FF possible" || echo "NOT ancestor"
D=/tmp/d72probe; rm -rf $D; mkdir -p $D
git archive FETCH_HEAD builds/demo72 | tar -x -C $D
ls -la $D/builds/demo72/ | head -n 50
wc -c $D/builds/demo72/game3.js $D/builds/demo72/page3.html $D/builds/demo72/build3.py $D/builds/demo72/test3.mjs $D/builds/demo72/world.js
echo "== assets dir =="; find $D/builds/demo72/assets -maxdepth 2 | head -n 30
echo "== build3.py =="; cat $D/builds/demo72/build3.py
