#!/bin/bash
set -u
grep -B3 -A12 'collectTick' /tmp/unit146.log | head -40
grep -n 'mp: build3 carries' ~/nf-audio-wt/builds/demo146/test3.mjs
grep -n 'MW-1: build3' ~/nf-audio-wt/builds/demo146/test3.mjs
cd ~/nf-audio-wt/builds/demo146 || exit 10
sed -n "$(grep -n 'mp: build3 carries' test3.mjs | head -1 | cut -d: -f1),+0p" test3.mjs | head -c 2000; echo
sed -n "$(grep -n 'MW-1: build3' test3.mjs | head -1 | cut -d: -f1),+0p" test3.mjs | head -c 2000; echo
grep -n 'makeClient' test3.mjs | head -5
