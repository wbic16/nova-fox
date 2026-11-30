#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
ls $A/*.mjs
wc -l $A/probe-1023.mjs 2>/dev/null || ls $A/../.. 2>/dev/null | head
find ~/nf-env/areas/demo33 -maxdepth 3 -name 'probe*' -o -maxdepth 3 -name 'cdp*' | head
