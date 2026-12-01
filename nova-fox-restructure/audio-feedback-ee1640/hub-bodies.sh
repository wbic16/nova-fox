#!/bin/bash
set -u
cd ~/nf-cadence-wt/builds/demo142 || exit 10
show(){ echo "===== game3.js $1-$2 ====="; sed -n "$1,$2p" game3.js; }
show 3011 3072
show 3150 3245
show 4460 4560
show 11480 11540
show 12180 12540
show 6750 6785
show 1890 1965
