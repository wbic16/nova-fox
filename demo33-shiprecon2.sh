#!/bin/bash
cat ~/nf-env/bin/nf-stage.sh
echo =====TOKEN=====
grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-env/areas/demo33/engine/integration/game3.js | sort | uniq -c
echo =====EE NOW=====
python3 -c "import time; print((int(time.time()) - 1795327200)//420 + 1)"
