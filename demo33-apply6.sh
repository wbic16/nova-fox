#!/bin/bash
set -e
A=~/nf-env/areas/demo33
for f in demo33-fix-api.py demo33-fix-pins.py; do cp ~/$f $A/; done
python3 $A/demo33-fix-api.py $A/engine/integration $A/builds/demo34
python3 $A/demo33-fix-pins.py $A/engine/integration $A/builds/demo34
cd $A/engine/integration && python3 build3.py 2>&1 | tail -1
cd $A/builds/demo34 && python3 build3.py 2>&1 | tail -1
