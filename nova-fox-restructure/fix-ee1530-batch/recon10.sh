#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
grep -n "^EE\|EE = \|NF_SHIP_EE" build3.py page3.html | head
grep -rn "EE" build3.py | sed -n '1,15p'
cd ~/nf-ee1522 && git status --porcelain | head
