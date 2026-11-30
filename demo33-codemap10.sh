#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== test3 head =="
head -40 $A/test3.mjs
echo "== sample pins: aggro / transit =="
grep -n 'aggro\|transit\|warp' $A/test3.mjs | head -20
echo "== nf-jenkins.sh usage =="
head -30 ~/nf-env/bin/nf-jenkins.sh
echo "== probe-1023 location =="
ls ~/nf-env/areas/demo33/builds/demo31/ | grep -i probe
ls ~/nf-repo/builds/demo31/ 2>/dev/null | grep -i probe
