#!/bin/bash
set -e
A=~/nf-env/areas/demo33
python3 ~/demo33-edit-build3.py $A/builds/demo34/build3.py
python3 ~/demo33-edit-build3.py $A/engine/integration/build3.py
diff -q $A/builds/demo34/build3.py $A/engine/integration/build3.py && echo BUILD3-MATCH
cd $A/builds/demo34 && python3 build3.py --lite 2>&1 | tail -5
ls -la lite.html index.html | awk '{print $5, $9}'
