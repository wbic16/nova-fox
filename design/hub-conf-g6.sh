#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
awk '/^<<<<<<</{n++; show=(n==6)} show{print NR": "$0} /^>>>>>>>/{show=0}' game3.js
