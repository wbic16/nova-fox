#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
grep -n 'the warp is real' $A/test3.mjs
sed -n "$(grep -n 'the warp is real' $A/test3.mjs | head -1 | cut -d: -f1 | awk '{print $1-14","$1+4}')p" $A/test3.mjs
