#!/bin/bash
set -u
cd ~/nf-cadence-wt/builds/demo142 || exit 10
show(){ echo "===== $1-$2 ====="; sed -n "$1,$2p" game3.js; }
show 7204 7330
show 7330 7485
show 7479 7720
show 8090 8270
show 8468 8530
show 8645 8785
show 10290 10590
show 12925 13005
show 13880 14340
