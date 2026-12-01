#!/bin/bash
set -e
A=~/nf-env/areas/demo33
for f in demo33-fix-battle.py demo33-edit-test2.py; do cp ~/$f $A/; done
python3 $A/demo33-fix-battle.py $A/engine/integration $A/builds/demo34
python3 $A/demo33-edit-test2.py $A/engine/integration $A/builds/demo34
cd $A/engine/integration && python3 build3.py 2>&1 | tail -2
cd $A/builds/demo34 && python3 build3.py 2>&1 | tail -2
