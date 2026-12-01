#!/bin/bash
set -u
cd ~/nf-cadence-wt/builds/demo142 || exit 10
show(){ echo "===== game3.js $1-$2 ====="; sed -n "$1,$2p" game3.js; }
show 620 960
show 3020 3260
show 4440 4640
show 5420 5580
show 6040 6480
show 7140 7500
show 8080 8280
show 8460 8780
show 10290 10590
show 11480 11540
show 12180 12230
show 12830 12875
show 13870 14320
