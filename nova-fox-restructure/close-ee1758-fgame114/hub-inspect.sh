#!/bin/bash
set +e
cd ~/nf-repo || exit 1
STAMP=bba1e5648515553d92170dc7d25e570f029c284a
git show $STAMP:builds/demo172/test3.mjs | sed -n '9860,10020p'
echo "--- counts ---"
git show $STAMP:builds/demo172/test3.mjs | grep -c 'fgame114:'
git show $STAMP:builds/demo172/test3.mjs | grep -o 'fgame114:' | wc -l
