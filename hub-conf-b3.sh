#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
awk '/^<<<<<<</{show=1} show{print NR": "$0} /^>>>>>>>/{show=0}' build3.py
