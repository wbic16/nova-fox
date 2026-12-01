#!/bin/bash
set +e
cp /tmp/w159.js /tmp/sim/w159.mjs
cp /tmp/w158.js /tmp/sim/w158.mjs
cp /tmp/sim.mjs /tmp/sim/sim.mjs
cd /tmp/sim && node sim.mjs 2>&1
echo "=== SIM WRAPPER DONE ==="
