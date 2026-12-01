#!/bin/bash
set -u
B=~/nf-build-ee1747/builds/demo171/build3.py
sed -n '290,330p' "$B"; echo ....; sed -n '440,540p' "$B"
ls ~/nf-build-ee1747/builds/demo171/ | head -30
grep -rn "nova-fox.phext" ~/nf-build-ee1747/builds/demo171/*.py ~/nf-build-ee1747/builds/demo171/*.sh 2>/dev/null | head
