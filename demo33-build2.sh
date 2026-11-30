#!/bin/bash
set -e
A=~/nf-env/areas/demo33/engine/integration
cd $A && python3 build3.py 2>&1 | tail -5
ls -la $A/index.html
grep -c 'NF_SHIP_EE:' $A/index.html || true
grep -c 'tunnelCoord' $A/index.html || true
grep -c 'buildWarpPass' $A/index.html || true
