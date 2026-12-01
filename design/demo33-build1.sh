#!/bin/bash
ls ~/nf-env/bin/
A=~/nf-env/areas/demo33/engine/integration
head -30 $A/build3.py | grep -n 'usage\|argv\|lite' | head
