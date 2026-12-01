#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
sed -n '5690,5700p' test3.mjs
sed -n '9980,9995p' test3.mjs
sed -n '10817,10860p' test3.mjs
