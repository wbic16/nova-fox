#!/bin/bash
set -u
cd ~/nf-cadence-wt/builds/demo142 || exit 10
show(){ echo "===== $1 lines $2-$3 ====="; sed -n "$2,$3p" "$1"; }
show game3.js 1 220
show game3.js 200 640
show build3.py 1 220
show build3.py 220 460
show page3.html 1 260
