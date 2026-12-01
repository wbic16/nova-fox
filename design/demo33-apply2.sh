#!/bin/bash
set -e
A=~/nf-env/areas/demo33
# renumber: the loop's Item #1 tree took builds/demo33 (exo c876a5f);
# this EE 1034 batch lands as builds/demo34.
if [ -d $A/builds/demo33 ] && [ ! -d $A/builds/demo34 ]; then mv $A/builds/demo33 $A/builds/demo34; fi
ls $A/builds/
cp ~/demo33-edit-test1.py $A/
python3 $A/demo33-edit-test1.py $A/engine/integration $A/builds/demo34
